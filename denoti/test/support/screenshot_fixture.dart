import 'dart:convert';
import 'dart:typed_data';

// An 8 × 8 black square, identical to the API's JPEG test fixture.
Uint8List supportJpeg() => base64Decode(
  '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwc'
  'KDcpLDAxNDQ0Hyc5PTgyPC4zNDL/wAALCAAIAAgBAREA/8QAFAABAAAAAAAAAAAAAAAAAAAACP/EABQQAQAAAAAAAAAAA'
  'AAAAAAAAAD/2gAIAQEAAD8AP7//2Q==',
);
