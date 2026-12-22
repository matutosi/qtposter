// 用紙・書体・文字サイズ・色・ロゴ (qt-options) は qtposter.lua が Typst の値に直して渡す．
#show: doc => qtposter(
$if(title)$title: [$title$],$endif$
$if(subtitle)$subtitle: [$subtitle$],$endif$
authors: ($for(qt-author)$[$qt-author$],$endfor$),
institutes: ($for(qt-institute)$[$qt-institute$],$endfor$),
$if(note)$note: [$note$],$endif$
$qt-options$
doc,
)
