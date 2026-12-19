-- Standard setup also needs `latexmk` (build) and `zathura` (forward search);
-- both are currently missing on this machine. Install them with your TeX
-- distribution / distro packages, then :TexlabBuild and forward search work.
-- TODO: Those lines are AI bla bla bla, I don't write latex that often
return {
  settings = {
    texlab = {
      build = {
        executable = "latexmk",
        args = {
          "-pdf",
          "-interaction=nonstopmode",
          "-synctex=1",
          "-outdir=build",
          "%f",
        },
        onSave = false,
        forwardSearchAfter = false,
      },
      forwardSearch = {
        executable = "zathura",
        args = { "--synctex-forward", "%l:1:%f", "%p" },
      },
      chktex = {
        onOpenAndSave = true,
        onEdit = false,
      },
      formatterLineLength = 80,
      latexFormatter = "latexindent",
      latexindent = {
        modifyLineBreaks = false,
      },
    },
  },
}
