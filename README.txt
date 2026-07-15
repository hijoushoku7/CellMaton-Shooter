テーマ３：Windows版簡易環境
 
 1. C-Programming-5.zipを利用しているパソコンのEドライブのtmpフォルダに保存し解凍する（保存場所はどこでもよいが，以下の説明はtmpに保存しているとして説明）．

2. Windowsのコマンドプロンプトを開き，次のコマンドを入力する．
cd E:\tmp\C-Programming-5
path .\bin
（ここで \ はバックスラッシュあるいは半角￥マーク）

これでテキストに記載しているコマンドは，逆アセンブルのコマンドdas-arm，オブジェクトダンプコマンドod以外利用可能となる．この簡易環境では，3.1.9の逆アセンブルは実行できないので省いてよい．テキストに記載しているコマンドは，入力を簡単にするために，正式なコマンドを次のように短いコマンドに置き換えているため，簡易環境においては，正式コマンドを入力する必要がある．

(簡易環境) ←（正式コマンド）
cc-arm -S ← arm-none-eabi-gcc -S
as-arm -o ← arm-none-eabi-as -o
ld-arm -Ttext 0x02000000 -o ← arm-none-eabi-ld -Ttext 0x02000000 -o
objcopy-arm -O binary ← arm-none-eabi-objcopy -O binary

3. 作成された実行プログラム（〇〇.binあるいは〇〇.mb）をエミュレータで実行する．エミュレータのアプリはbinフォルダ内に保存してある．
