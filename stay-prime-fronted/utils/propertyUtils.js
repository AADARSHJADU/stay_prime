/**
 * Formats a furnishing status string or boolean into a clean, human-readable display label.
 * e.g. 'semi-furnished' -> 'Semi-Furnished', 'furnished' -> 'Furnished', 'unfurnished' -> 'Unfurnished'
 * 
 * @param {string|boolean|null|undefined} status 
 * @returns {string}
 */
export const formatFurnishing = (status) => {
  if (!status && status !== false) return 'Unfurnished';
  if (typeof status === 'boolean') {
    return status ? 'Furnished' : 'Unfurnished';
  }
  const val = String(status).trim().toLowerCase();
  if (val === 'semi-furnished' || val === 'semi_furnished' || val === 'semi furnished' || val === 'semi') {
    return 'Semi-Furnished';
  }
  if (val === 'furnished' || val === 'fully furnished' || val === 'fully-furnished' || val === 'true') {
    return 'Furnished';
  }
  if (val === 'unfurnished' || val === 'false') {
    return 'Unfurnished';
  }
  return val
    .split(/[-_\s]+/)
    .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
    .join('-');
};
