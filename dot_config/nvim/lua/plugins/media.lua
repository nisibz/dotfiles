return {
  -- Snacks' built-in image viewer only speaks the Kitty graphics protocol.
  -- Windows Terminal draws Sixel, so image.nvim and pdf-view.nvim own image
  -- and PDF buffers instead. Turn Snacks' handlers off to avoid two plugins
  -- fighting over the same file.
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = false,
        formats = {},
      },
    },
  },
  {
    -- Inline images (PNG, JPEG, GIF, WebP, ...) through Sixel + ImageMagick CLI
    "3rd/image.nvim",
    build = false,
    opts = {
      backend = "sixel",
      processor = "magick_cli",
      -- The WSL pty reports a cell as 8x16 px, so 85% here ends up roughly
      -- 60% of the real window height in Windows Terminal.
      max_height_window_percentage = 85,
      integrations = {
        markdown = {
          enabled = true,
          -- Keep prose light: show a picture only under the cursor, as a popup
          only_render_image_at_cursor = true,
          only_render_image_at_cursor_mode = "popup",
        },
        asciidoc = { enabled = false },
        typst = { enabled = false },
        neorg = { enabled = false },
        syslang = { enabled = false },
      },
    },
  },
  {
    -- PDF (and EPUB/CBZ/XPS) pages rendered as images in a normal buffer
    "rohit746/pdf-view.nvim",
    lazy = false,
    opts = {
      -- Windows Terminal's pty does not pass pixel sizes through to WSL, so
      -- pdf-view would guess 16x32. Measured for the default 12pt Cascadia Mono;
      -- one pixel shorter than measured so a page never runs under the statusline.
      -- If you change the Windows Terminal font size, adjust this to match.
      cell_size = { 10, 20 },
    },
  },
}
