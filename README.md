# studymg
域名 = 门牌号（ilumico.org）
小主机上的网站 = 房子（已经在跑）
Cloudflare 隧道 = 把门牌号接到房子上的线

下面按顺序做，做完一步再说「好了」。

第 0 步：确认两件事
电脑/手机浏览器能打开小主机本地地址：
http://127.0.0.1:8080
（在小主机上打开。能进登录页就说明网站在跑。）

域名是在 Cloudflare 买的 ilumico.org（你说是，那就对了）。

第 1 步：打开 Cloudflare 网页（在任意电脑）
打开：https://dash.cloudflare.com
登录你买域名的那个账号
点进 ilumico.org
先不用改别的设置，能点进去就行。

做完回复：第1步好了

第 2 步：在小主机上装 Cloudflare 工具（如果以前装过可跳过）
在 Mint 小主机 打开「终端」，复制粘贴（有密码就输入登录密码）：


bash ~/Desktop/ilumico_mint_deploy1/scripts/03_install_cloudflared.sh
如果提示找不到文件，先告诉我，我给你换路径。

最后出现类似 cloudflared version ... 就成功。

做完回复：第2步好了

第 3 步：把域名绑到网站（关键）
先确认 Windows 桌面上有这个文件：
Ilumico\Deploy\ilumico_mint_deploy1\scripts\10_setup_named_tunnel.sh

把它拷到小主机同一位置：
桌面/ilumico_mint_deploy1/scripts/

然后在小主机终端执行：


chmod +x ~/Desktop/ilumico_mint_deploy1/scripts/10_setup_named_tunnel.sh
bash ~/Desktop/ilumico_mint_deploy1/scripts/10_setup_named_tunnel.sh ilumico.org
中间会让你 登录 Cloudflare（浏览器打开链接）→ 选 ilumico.org → 允许。

跑完后用的就是：

https://ilumico.org

（可能要等 1～3 分钟才打得开。）
