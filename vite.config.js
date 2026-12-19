import { defineConfig } from "vite";
import vue from "@vitejs/plugin-vue";

// L'application Vue vit dans app/ ; « npm run build » produit dist/ (à téléverser avec api/, admin/ et includes/).
// En développement (« npm run dev »), les appels à api/ et admin/ sont relayés vers le serveur PHP local :
//   php -S localhost:8080   (à lancer à la racine du dépôt, dans un autre terminal)
export default defineConfig({
  root: "app",
  base: "./",
  plugins: [vue()],
  build: { outDir: "../dist", emptyOutDir: true },
  server: {
    port: 5173,
    proxy: {
      "/api": "http://localhost:8080",
      "/admin": "http://localhost:8080",
    },
  },
});
