import { Category } from '../models/category.js';
import { saveImage } from '../services/images.js';
import { HttpError } from '../utils/httpError.js';
import { isDuplicateKeyError } from '../utils/duplicateKey.js';

const toCategory = ({ id, categoryName, categoryPic }) => ({ id, categoryName, categoryPic });

export async function listCategories(_req, res) {
  const categories = await Category.find().sort('categoryName');
  res.json({ data: categories.map(toCategory) });
}

export async function addCategory(req, res) {
  const { categoryName } = req.valid;
  const exists = new HttpError(409, 'This category already exists.');
  if (await Category.exists({ categoryName })) throw exists;
  try {
    const category = await Category.create({ categoryName, categoryPic: await saveImage(req.file) });
    res.status(201).json({ data: toCategory(category) });
  } catch (error) {
    throw isDuplicateKeyError(error) ? exists : error;
  }
}
