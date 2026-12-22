" vimrc
"
"Vundle
    set nocompatible              " be iMproved, required
    filetype off                  " required
"set the runtime path to include Vundle and initialize
if has('win32') || has('win64')
    set rtp+=~/vimfiles/bundle/Vundle.vim
    call vundle#begin('~/vimfiles/bundle')
else
    set rtp+=~/.vim/bundle/Vundle.vim
    call vundle#begin('~/.vim/bundle')
endif
"let Vundle manage Vundle, required
    Plugin 'VundleVim/Vundle.vim'
"Vundle Plugins
    Plugin 'morhetz/gruvbox' " gruvbox color
    Plugin 'tpope/vim-surround' " better html editing
    Plugin 'tpope/vim-repeat' " dot command repeats on more stuff
    Plugin 'scrooloose/nerdtree' " file explorer tree
    Plugin 'gregsexton/MatchTag' " html tag matching
    Plugin 'prabirshrestha/vim-lsp'
    Plugin 'mattn/vim-lsp-settings'
    Plugin 'ervandew/supertab' "tab completion at any time
"    Plugin 'davidhalter/jedi-vim'
    call vundle#end()
"End Vundle

" Language Server Commands
" Map \h in normal mode and run LspHover over an error
nnoremap <Leader>h :LspHover<Cr>
nnoremap <Leader>n :LspNextError<Cr>
nnoremap <Leader>m :LspPreviousError<Cr>
nnoremap <Leader>f :LspDocumentFormat<Cr>

    set omnifunc=syntaxcomplete:#Complete
    set completeopt=menu,menuone,noselect


"   load filetype-specific indent files
"   enable after vundle
    filetype plugin indent on 

"   Set font and font-height
if has('gui_running') && (has('win32') || has('win64'))
    set guifont=Consolas:h18
endif

    colorscheme gruvbox
    set background=dark

    set encoding=utf-8 
    
    "enables syntax processing
    syntax enable 
    
    "enable side numbers
    set number 
    
    "enables ruler
    set ruler 
    
    " enables auto complete in command line 
    set wildmode=longest,list,full
    
    "visual auto-complete for command menu
    set wildmenu 
    
    set autoindent
    
    " Wrapped lines visually indented
    set breakindent
    
    " Wrapped lines are preceeded by '..'
    set showbreak=.. 

    "show command in bottom bar
    set showcmd 
    
    "highlight matching [{()}]
    set showmatch 
    
    " SEARCHING 
    set incsearch "searches as characters are entered
    set hlsearch "highlights matches
    
    " Enable manual folding
    setlocal foldmethod=manual

    "highlights cursor line
    set cursorline 
    
    hi CursorLine cterm=NONE
    
    hi CursorLineNr term=bold ctermfg=11 gui=bold guifg=Yellow 

    "Sets file types to be ignored by wildcard
    set wildignore=*.swp,*.pyc 


"   Pane Switching Shortcuts
    nnoremap <c-h> <c-w>h
    nnoremap <c-j> <c-w>j
    nnoremap <c-k> <c-w>k
    nnoremap <c-l> <c-w>l

"   More Natural Window Splitting
    set splitbelow 
    set splitright


"   GUI
   
"   Toggle menu +=m is show -=m is hide
    set guioptions+=m 

"   Toggle tool bar +=T is show -=T is hide
    set guioptions-=T 

" Mac stuff
"    set term=screen-256color

" Transparent terminal with background colorschemes
hi Normal ctermbg=none

" Backspace/Delete setting
" Allows for backspace to go back past the point of indent
set backspace=2
set backspace=indent,eol,start

" Map \C to copy the whole file to the system clipboard
nnoremap <leader>C :%y+<Enter>

" Map \c to copy to the system clipboard
" Visual mode: \c copies the selection. Normal mode: \c takes a motion (\cc line, \ciw word)
nnoremap <leader>c "+y
nnoremap <leader>cc "+yy
vnoremap <leader>c "+y
