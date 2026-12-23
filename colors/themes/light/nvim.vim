" Name:   theme
" Author: (me)

hi! clear
if exists("syntax_on")
  syntax reset
endif

let g:colors_name = "theme"
set termguicolors
set background=light

" Editor UI and Syntax Highlighting
"
" group           guifg         guibg         gui
hi Normal       guifg=#000000 guibg=#ffffff gui=NONE
hi Comment      guifg=#484848 guibg=NONE    gui=italic
hi Constant     guifg=#103310 guibg=NONE    gui=NONE
hi String       guifg=#4a704e guibg=NONE    gui=NONE
hi Identifier   guifg=#484848 guibg=NONE    gui=NONE
hi Function     guifg=#000000 guibg=NONE    gui=bold
hi Statement    guifg=#000000 guibg=NONE    gui=bold
hi PreProc      guifg=#103310 guibg=NONE    gui=NONE
hi Type         guifg=#000000 guibg=NONE    gui=NONE
hi Special      guifg=#2e2e2e guibg=NONE    gui=NONE
hi Operator     guifg=#103310 guibg=NONE    gui=NONE
hi Todo         guifg=NONE    guibg=#dce8dc gui=bold,underline
hi Error        guifg=#bbbbbb guibg=#a30000 gui=bold,undercurl
hi ErrorMsg     guifg=#bbbbbb guibg=#a30000 gui=bold,undercurl
hi WarningMsg   guifg=#ffdddd guibg=#2e2e2e gui=NONE

" UI Elements
hi Cursor       guifg=#000000 guibg=#b0ffb0 gui=NONE
hi CursorLine   guifg=NONE    guibg=#dce8dc gui=NONE
hi CursorLineNr guifg=#2a4c2a guibg=NONE    gui=bold
hi CursorColumn guifg=NONE    guibg=#dce8dc gui=NONE
hi Visual       guifg=#000000 guibg=#e0e8b0 gui=NONE
hi ColorColumn  guifg=NONE    guibg=#ededed gui=NONE
hi LineNr       guifg=#bbbbbb guibg=NONE    gui=NONE
hi NonText      guifg=#bbbbbb guibg=NONE    gui=NONE
hi VertSplit    guifg=#bbbbbb guibg=#484848 gui=NONE
hi StatusLine   guifg=#2a4c2a guibg=#ededed gui=bold
hi StatusLineNC guifg=#484848 guibg=#bbbbbb gui=NONE
hi Pmenu        guifg=#2e2e2e guibg=#bbbbbb gui=NONE
hi PmenuSel     guifg=#000000 guibg=#e0e8b0 gui=NONE
hi PmenuSbar    guifg=NONE    guibg=#bbbbbb gui=NONE
hi PmenuThumb   guifg=#4a704e guibg=#4a704e gui=NONE
hi Search       guifg=NONE    guibg=#e0e8b0 gui=NONE
hi IncSearch    guifg=#000000 guibg=#e0e8b0 gui=NONE
hi MatchParen   guifg=#000000 guibg=#dce8dc gui=bold
hi Folded       guifg=NONE    guibg=#f0fff0 gui=NONE

" Diffs
hi DiffAdd      guifg=NONE    guibg=#dce8dc gui=NONE
hi DiffDelete   guifg=NONE    guibg=#ffdddd gui=NONE
hi DiffChange   guifg=NONE    guibg=#f0fff0 gui=NONE
hi DiffText     guifg=#000000 guibg=#e0e8b0 gui=bold

hi SpellBad     guifg=#a30000 guibg=#bbbbbb gui=undercurl
hi SpellCap     guifg=#a30000 guibg=#bbbbbb gui=undercurl
hi SpellLocal   guifg=#a30000 guibg=#bbbbbb gui=undercurl
hi SpellRare    guifg=#a30000 guibg=#bbbbbb gui=undercurl

" Linking common groups for consistency
hi! link Number Constant
hi! link Boolean Constant
hi! link Float Constant
hi! link Character Constant
hi! link Keyword Statement
hi! link Conditional Statement
hi! link Repeat Statement
hi! link Label Statement
hi! link Exception Statement
hi! link Define PreProc
hi! link Include PreProc
hi! link Macro PreProc
hi! link PreCondit PreProc
hi! link StorageClass Type
hi! link Structure Type
hi! link Typedef Type
hi! link Title Function
hi! link StatusLine CursorLine

" Plugin-specific highlights
hi! EyelinerPrimary             guifg=#ffffff guibg=#000000 gui=bold
hi! EyelinerSecondary           guifg=#000000 guibg=#bbbbbb gui=bold
hi! LspInlayHint                guifg=#6e562c guibg=NONE    gui=NONE
hi! DiagnosticInfo              guifg=#D68E83 guibg=NONE    gui=NONE
hi! DiagnosticHint              guifg=#C4685E guibg=NONE    gui=NONE
hi! DiagnosticWarn              guifg=#A52A2A guibg=NONE    gui=NONE
hi! DiagnosticError             guifg=#ff0000 guibg=NONE    gui=NONE
hi! DiagnosticUnderlineInfo     guisp=#D68E83 guibg=NONE    gui=underdotted
hi! DiagnosticUnderlineHint     guisp=#C4685E guibg=NONE    gui=underdotted
hi! DiagnosticUnderlineWarn     guisp=#ff0000 guibg=NONE    gui=underdashed
hi! DiagnosticUnderlineError    guisp=#ff0000 guibg=NONE    gui=underdouble
hi! QuickFixLine                guifg=#b0ffb0 guibg=NONE    gui=bold
hi! TabLineSel                  guifg=#b0ffb0 guibg=NONE    gui=bold
hi! TabLineFill                 guifg=#b0ffb0 guibg=NONE    gui=bold
hi! TabLine                     guifg=#484848 guibg=#ededed gui=NONE
hi! BufferInactiveMod           guifg=#a30000 guibg=#ededed gui=NONE
hi! BufferVisibleMod            guifg=#a30000 guibg=#ededed gui=NONE
hi! BufferCurrent               guifg=#000000 guibg=NONE    gui=bold
hi! SignColumn                  guifg=NONE    guibg=NONE    gui=NONE
