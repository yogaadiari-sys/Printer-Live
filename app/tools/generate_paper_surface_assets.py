from __future__ import annotations

import argparse
import hashlib
import io
import re
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ENVIRONMENT_PATH = 'background/PFP_Printer_Environment_No_Paper.png'
PAPER_TEXTURE_PATH = 'background/PFP_Printer_Paper_Texture.png'


def parse_grid(path: Path):
    source = path.read_text(encoding='utf-8')
    y_match = re.search(
        r'static const List<double> rowY\s*=\s*\[(.*?)\];',
        source,
        re.S,
    )
    x_match = re.search(
        r'static const List<String> _encodedRows\s*=\s*\[(.*?)\];',
        source,
        re.S,
    )
    top_match = re.search(
        r'static const double topCapY\s*=\s*([0-9.]+)',
        source,
    )
    bottom_match = re.search(
        r'static const double bottomCapY\s*=\s*([0-9.]+)',
        source,
    )
    if (
        y_match is None
        or x_match is None
        or top_match is None
        or bottom_match is None
    ):
        raise RuntimeError('Cannot read the paper grid from its Dart source.')

    row_y = [
        float(value)
        for value in re.findall(r'-?\d+(?:\.\d+)?', y_match.group(1))
    ]
    encoded_rows = re.findall(r"'([^']+)'", x_match.group(1))
    row_x = [
        [float(value) for value in row.split(',')]
        for row in encoded_rows
    ]
    if (
        len(row_y) != 15
        or len(row_x) != 15
        or any(len(row) != 11 for row in row_x)
    ):
        raise RuntimeError('The measured paper grid must remain 15 x 11.')

    top_cap_y = float(top_match.group(1))
    bottom_cap_y = float(bottom_match.group(1))
    if bottom_cap_y <= row_y[-1]:
        raise RuntimeError('The hidden underside must continue below the measured grid.')
    top_row = [
        row_x[0][column]
        + (row_x[0][column] - row_x[1][column])
        * (row_y[0] - top_cap_y)
        / (row_y[1] - row_y[0])
        for column in range(11)
    ]
    surface_y = [top_cap_y, *row_y]
    surface_x = [top_row, *row_x]
    return row_y, row_x, surface_y, surface_x


def surface_polygon(surface_y, surface_x):
    points = [
        (surface_x[0][column], surface_y[0])
        for column in range(11)
    ]
    points.extend(
        (surface_x[row][-1], surface_y[row])
        for row in range(1, len(surface_y))
    )
    points.extend(
        (surface_x[row][0], surface_y[row])
        for row in range(len(surface_y) - 1, 0, -1)
    )
    return points


def make_mask(points, size, expand_px=0):
    scale = 4
    mask = Image.new('L', (size[0] * scale, size[1] * scale), 0)
    draw = ImageDraw.Draw(mask)
    draw.polygon(
        [(round(x * scale), round(y * scale)) for x, y in points],
        fill=255,
    )
    mask = mask.resize(size, Image.Resampling.LANCZOS)
    if expand_px:
        mask = mask.filter(ImageFilter.MaxFilter(expand_px * 2 + 1))
    return mask


def smooth_rows(values, radius=5):
    padded = np.pad(values, ((radius, radius), (0, 0)), mode='edge')
    result = np.zeros_like(values)
    for offset in range(radius * 2 + 1):
        result += padded[offset:offset + len(values)]
    return result / (radius * 2 + 1)


def smooth_noise(values, radius_x, radius_y):
    result = values.astype(np.float32, copy=False)
    if radius_x:
        padded = np.pad(
            result,
            ((0, 0), (radius_x, radius_x)),
            mode='reflect',
        )
        cumulative = np.cumsum(padded, axis=1, dtype=np.float32)
        cumulative = np.pad(cumulative, ((0, 0), (1, 0)), mode='constant')
        result = (
            cumulative[:, 2 * radius_x + 1:]
            - cumulative[:, :-2 * radius_x - 1]
        ) / (2 * radius_x + 1)
    if radius_y:
        padded = np.pad(
            result,
            ((radius_y, radius_y), (0, 0)),
            mode='reflect',
        )
        cumulative = np.cumsum(padded, axis=0, dtype=np.float32)
        cumulative = np.pad(cumulative, ((1, 0), (0, 0)), mode='constant')
        result = (
            cumulative[2 * radius_y + 1:, :]
            - cumulative[:-2 * radius_y - 1, :]
        ) / (2 * radius_y + 1)
    return result


def build_environment(original, row_y, row_x, surface_y, surface_x):
    source = np.asarray(original.convert('RGB'), dtype=np.float32)
    height, width, _ = source.shape
    y_values = np.arange(height, dtype=np.float32)
    left_edge = np.interp(
        y_values,
        surface_y,
        [row[0] for row in surface_x],
        left=surface_x[0][0],
        right=row_x[-1][0],
    )
    right_edge = np.interp(
        y_values,
        surface_y,
        [row[-1] for row in surface_x],
        left=surface_x[0][-1],
        right=row_x[-1][-1],
    )

    red, green, blue = source[:, :, 0], source[:, :, 1], source[:, :, 2]
    wood_pixels = (
        (red > green * 1.13)
        & (green > blue * 1.10)
        & (red > 35)
        & (green < 190)
        & (blue < 155)
    )
    left_base = np.zeros((height, 3), dtype=np.float32)
    right_base = np.zeros((height, 3), dtype=np.float32)
    for y in range(height):
        sample_y = int(np.clip(y, 280, 1210))
        left_x = int(round(left_edge[sample_y]))
        right_x = int(round(right_edge[sample_y]))
        left_slice = slice(max(50, left_x - 150), max(51, left_x - 8))
        right_slice = slice(
            min(width - 2, right_x + 8),
            min(width - 1, right_x + 150),
        )
        left_band = source[sample_y, left_slice]
        right_band = source[sample_y, right_slice]
        left_samples = left_band[wood_pixels[sample_y, left_slice]]
        right_samples = right_band[wood_pixels[sample_y, right_slice]]
        if len(left_samples) < 8:
            left_samples = left_band
        if len(right_samples) < 8:
            right_samples = right_band
        left_base[y] = (
            np.median(left_samples, axis=0)
            if len(left_samples)
            else (left_base[y - 1] if y else [110, 70, 36])
        )
        right_base[y] = (
            np.median(right_samples, axis=0)
            if len(right_samples)
            else (right_base[y - 1] if y else [110, 70, 36])
        )

    left_base = smooth_rows(left_base)
    right_base = smooth_rows(right_base)

    rng = np.random.default_rng(20270102)
    fine = smooth_noise(
        rng.normal(0, 1, (height, width)).astype(np.float32),
        7,
        1,
    )
    medium = smooth_noise(
        rng.normal(0, 1, (height, width)).astype(np.float32),
        36,
        3,
    )
    coarse = smooth_noise(
        rng.normal(0, 1, (height, width)).astype(np.float32),
        110,
        11,
    )
    warp = smooth_noise(
        rng.normal(0, 1, (height, width)).astype(np.float32),
        95,
        24,
    ) * 2.2
    warp += smooth_noise(
        rng.normal(0, 1, (height, width)).astype(np.float32),
        32,
        11,
    ) * 0.7

    y_grid, x_grid = np.mgrid[0:height, 0:width].astype(np.float32)
    phase = (y_grid + warp) / 5.7
    lines = 0.012 * np.sin(phase * 2 * np.pi)
    lines += 0.006 * np.sin(phase * 2 * np.pi * 0.43 + 0.9)
    intensity = (
        1
        + 0.030 * fine
        + 0.036 * medium
        + 0.018 * coarse
        + lines
    )

    horizontal = np.clip(x_grid / max(1, width - 1), 0, 1)
    base = (
        left_base[:, None, :] * (1 - horizontal[:, :, None])
        + right_base[:, None, :] * horizontal[:, :, None]
    )
    wood = base * intensity[:, :, None]
    for center_x, center_y, radius_x, radius_y, amount in [
        (390, 420, 65, 11, -0.055),
        (1100, 760, 80, 12, -0.045),
        (760, 1120, 58, 10, -0.040),
        (250, 950, 42, 8, -0.030),
    ]:
        radius = (
            ((x_grid - center_x) / radius_x) ** 2
            + ((y_grid - center_y) / radius_y) ** 2
        )
        knot = np.exp(-radius * 2.6) * (
            1 + 0.24 * np.cos(np.sqrt(radius) * 18)
        )
        wood *= 1 + amount * knot[:, :, None]
    front_shadow = np.clip((y_grid - 1240) / 230, 0, 1)
    wood *= 1 - 0.18 * front_shadow[:, :, None]
    wood = np.clip(wood, 0, 255).astype(np.uint8)

    result = wood.astype(np.float32).copy()
    for y in range(int(surface_y[0]), int(row_y[-1]) + 1):
        left_x = int(round(left_edge[y]))
        right_x = int(round(right_edge[y]))
        left_width = min(52, max(1, left_x - 45))
        right_width = min(52, max(1, width - right_x - 45))
        for distance in range(left_width):
            x = left_x + distance
            if x >= width:
                break
            sample_x = max(0, left_x - 1 - distance)
            t = (distance + 1) / left_width
            t = t * t * (3 - 2 * t)
            result[y, x] = source[y, sample_x] * (1 - t) + wood[y, x] * t
        for distance in range(right_width):
            x = right_x - distance
            if x < 0:
                break
            sample_x = min(width - 1, right_x + 1 + distance)
            t = (distance + 1) / right_width
            t = t * t * (3 - 2 * t)
            result[y, x] = source[y, sample_x] * (1 - t) + wood[y, x] * t

    polygon = surface_polygon(surface_y, surface_x)
    replace_mask = make_mask(
        polygon,
        (width, height),
        expand_px=18,
    )
    replacement = np.asarray(replace_mask, dtype=np.float32)
    replacement[:int(surface_y[0]), :] = 0
    replacement[int(row_y[-1]) + 1:, :] = 0
    alpha = replacement / 255.0
    environment = source * (1 - alpha[:, :, None])
    environment += result * alpha[:, :, None]
    return Image.fromarray(
        np.clip(environment, 0, 255).astype(np.uint8),
        'RGB',
    )


def encode_png(image):
    output = io.BytesIO()
    image.save(output, format='PNG', compress_level=6, optimize=False)
    return output.getvalue()


def generate_bundle(bundle_path: Path, grid_path: Path):
    with zipfile.ZipFile(bundle_path, 'r') as source_zip:
        if (
            'background/PFP_Printer_Static_Background_With_Paper.png'
            not in source_zip.namelist()
        ):
            raise RuntimeError('Original static background is missing from the ZIP.')
        original = Image.open(
            io.BytesIO(
                source_zip.read(
                    'background/PFP_Printer_Static_Background_With_Paper.png'
                )
            )
        ).convert('RGB')
        if original.size != (1536, 1536):
            raise RuntimeError(f'Unexpected background dimensions: {original.size}')

        row_y, row_x, surface_y, surface_x = parse_grid(grid_path)
        polygon = surface_polygon(surface_y, surface_x)
        environment = build_environment(
            original,
            row_y,
            row_x,
            surface_y,
            surface_x,
        )
        paper_mask = make_mask(
            polygon,
            original.size,
            expand_px=3,
        )
        paper_texture = original.convert('RGBA')
        paper_texture.putalpha(paper_mask)

        new_files = {
            ENVIRONMENT_PATH: encode_png(environment),
            PAPER_TEXTURE_PATH: encode_png(paper_texture),
        }
        source_names = set(source_zip.namelist())
        if all(
            name in source_names and source_zip.read(name) == data
            for name, data in new_files.items()
        ):
            print('Paper surface layers are already current.')
            return

        buffer = io.BytesIO()
        with zipfile.ZipFile(
            buffer,
            'w',
            compression=zipfile.ZIP_DEFLATED,
            compresslevel=9,
        ) as target_zip:
            for info in source_zip.infolist():
                if info.filename in new_files:
                    continue
                target_zip.writestr(info, source_zip.read(info.filename))
            for name, data in new_files.items():
                info = zipfile.ZipInfo(name, date_time=(2027, 1, 2, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                info.external_attr = 0o644 << 16
                target_zip.writestr(
                    info,
                    data,
                    compress_type=zipfile.ZIP_DEFLATED,
                    compresslevel=9,
                )

    temporary = bundle_path.with_suffix(bundle_path.suffix + '.tmp')
    temporary.write_bytes(buffer.getvalue())
    temporary.replace(bundle_path)
    with zipfile.ZipFile(bundle_path, 'r') as result_zip:
        file_count = sum(
            not name.endswith('/')
            for name in result_zip.namelist()
        )
        if file_count != 34:
            raise RuntimeError(
                f'Expected 34 runtime files, got {file_count}.'
            )
    print(f'Updated runtime asset bundle: {bundle_path}')
    for name, data in new_files.items():
        print(
            f'{name}: {len(data)} bytes '
            f'sha256={hashlib.sha256(data).hexdigest()}'
        )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--bundle', type=Path, required=True)
    parser.add_argument('--grid', type=Path, required=True)
    args = parser.parse_args()
    generate_bundle(args.bundle, args.grid)


if __name__ == '__main__':
    main()
