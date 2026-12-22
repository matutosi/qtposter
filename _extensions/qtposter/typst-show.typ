#show: doc => qtposter(
$if(title)$title: [$title$],$endif$
$if(subtitle)$subtitle: [$subtitle$],$endif$
$if(qt-author)$authors: ($for(qt-author)$[$qt-author$],$endfor$),$endif$
$if(qt-institute)$institutes: ($for(qt-institute)$[$qt-institute$],$endfor$),$endif$
$if(note)$note: [$note$],$endif$
$if(paper)$paper: "$paper$",$endif$
$if(font)$font: ($for(font)$"$font$",$endfor$),$endif$
$if(font-size)$font-size: $font-size$,$endif$
$if(accent)$accent: rgb("#$accent$"),$endif$
$if(poster-logo)$logo: image("$poster-logo$"),$endif$
doc,
)
