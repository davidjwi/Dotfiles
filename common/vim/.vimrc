" vimrc
"
"Plugins (vim-plug)
    set nocompatible
" Plugins live outside ~/.vim so they never land in the dotfiles repo
if has('win32') || has('win64')
    let s:data = expand('$LOCALAPPDATA/vim')
else
    let s:data = expand('~/.local/share/vim')
endif
execute 'set runtimepath^=' . fnameescape(s:data)
" Download vim-plug on first run, then install the plugins
if empty(glob(s:data . '/autoload/plug.vim'))
    silent execute '!curl -fLo ' . shellescape(s:data . '/autoload/plug.vim') . ' --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
    autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif
call plug#begin(s:data . '/plugged')
    Plug 'morhetz/gruvbox' " gruvbox color
    Plug 'tpope/vim-surround' " better html editing
    Plug 'tpope/vim-repeat' " dot command repeats on more stuff
    Plug 'scrooloose/nerdtree' " file explorer tree
    Plug 'gregsexton/MatchTag' " html tag matching
    Plug 'prabirshrestha/vim-lsp'
    Plug 'mattn/vim-lsp-settings'
    Plug 'ervandew/supertab' "tab completion at any time
"    Plug 'davidhalter/jedi-vim'
call plug#end()
"End Plugins

" Language Server Commands
" Map \h in normal mode and run LspHover over an error
nnoremap <Leader>h :LspHover<Cr>
nnoremap <Leader>n :LspNextError<Cr>
nnoremap <Leader>m :LspPreviousError<Cr>
nnoremap <Leader>f :LspDocumentFormat<Cr>

    set omnifunc=syntaxcomplete:#Complete
    set completeopt=menu,menuone,noselect


"   load filetype-specific indent files
"   (plug#end already enables this)
    filetype plugin indent on 

"   Set font and font-height
if has('gui_running') && (has('win32') || has('win64'))
    set guifont=Consolas:h18
endif

    silent! colorscheme gruvbox " silent until the first PlugInstall finishes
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
