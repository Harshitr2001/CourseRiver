import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { v2 as cloudinary } from 'cloudinary';
import { env } from '../config/env.js';
import { HttpError } from '../utils/httpError.js';

export const UPLOADS_DIR = path.resolve(import.meta.dirname, '../..', env.UPLOADS_DIR);

const useCloudinary = Boolean(env.CLOUDINARY_CLOUD_NAME);

if (useCloudinary) {
  cloudinary.config({
    cloud_name: env.CLOUDINARY_CLOUD_NAME,
    api_key: env.CLOUDINARY_API_KEY,
    api_secret: env.CLOUDINARY_API_SECRET,
    secure: true,
  });
}

/** Reads the real type from the file content, because the sent name and type can lie. */
function detectExtension(buffer) {
  if (buffer.subarray(0, 3).equals(Buffer.from([0xff, 0xd8, 0xff]))) return 'jpg';
  if (buffer.subarray(0, 8).equals(Buffer.from('\x89PNG\r\n\x1a\n', 'latin1'))) return 'png';
  if (buffer.toString('latin1', 0, 4) === 'RIFF' && buffer.toString('latin1', 8, 12) === 'WEBP') return 'webp';
  return null;
}

const uploadToCloudinary = (buffer) =>
  new Promise((resolve, reject) => {
    cloudinary.uploader
      .upload_stream({ folder: 'courseriver', resource_type: 'image' }, (error, result) =>
        error ? reject(error) : resolve(result.secure_url),
      )
      .end(buffer);
  });

/** Stores an uploaded image and returns its address: a full URL, or a path on this server. */
export async function saveImage(file) {
  const extension = detectExtension(file.buffer);
  if (!extension) throw new HttpError(400, 'The image must be a JPEG, PNG or WebP file.');
  if (useCloudinary) return uploadToCloudinary(file.buffer);

  const name = `${crypto.randomUUID()}.${extension}`;
  await fs.mkdir(UPLOADS_DIR, { recursive: true });
  await fs.writeFile(path.join(UPLOADS_DIR, name), file.buffer);
  return `/uploads/${name}`;
}
