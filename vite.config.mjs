
import { respoCssPlugin } from "./vite-plugin-respo-css.mjs";

export default {
  plugins: [respoCssPlugin()],
  build: {
    minify: false,
  },
};
