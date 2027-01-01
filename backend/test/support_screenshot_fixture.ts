// An 8x8 black square encoded with cjpeg -optimize.
export const jpeg = Buffer.from(
  '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwc' +
  'KDcpLDAxNDQ0Hyc5PTgyPC4zNDL/wAALCAAIAAgBAREA/8QAFAABAAAAAAAAAAAAAAAAAAAACP/EABQQAQAAAAAAAAAAA' +
  'AAAAAAAAAD/2gAIAQEAAD8AP7//2Q==', 'base64');

// Fill a JPEG with legal comment segments to exercise byte limits without a large fixture.
export function paddedScreenshot(size: number) {
  const image = Buffer.alloc(size);
  jpeg.copy(image, 0, 0, 2);
  const end = size - jpeg.length + 2;
  for (let pos = 2; pos < end;) {
    const length = Math.min(32768, end - pos);
    image.writeUInt16BE(0xfffe, pos);
    image.writeUInt16BE(length - 2, pos + 2);
    pos += length;
  }
  jpeg.copy(image, end, 2);
  return image.toString('base64');
}
