mob
	var/V=1
	density=0
	Stat()
		var/list
			temp[0];temp2[0];temp3[0]
		for(var/mob/M in world)
			if(M.key in p)
				temp+=M
			else if(M.key in queue)
				continue
			else
				temp3+=M
		for(var/m in queue)
			for(var/mob/M in world)
				if(M.key==m)
					temp2+=M
		statpanel("Users","---Players---");for(var/mob/M in temp)
			statpanel("Users",M.key)
		statpanel("Users","---In Queue---");for(var/mob/M in temp2)
			statpanel("Users","[M.key] - [queue.Find(M.key)]\th")
		statpanel("Users","---Observers---");for(var/mob/M in temp3)
			statpanel("Users",M.key)
	proc
		removePlayingVerbs()
			src.verbs+=/mob/verb/JoinGame;src.verbs-=typesof(/mob/playing/verb)
		addPlayingVerbs()
			src.verbs-=/mob/verb/JoinGame;src.verbs+=typesof(/mob/playing/verb)
client
	Move()
		return
	command_text="say ";script={"<STYLE>BODY {background-color:"white";font-family:"Trebuchet MS";font-size:10px;color:"black";}IMG.icon {width: 16px; height: 16px}</STYLE>"}
world
	view="12x13";turf=/turf/bg;hub="BenG.Breakthrough"
var
	list
		p=list();objects[2];moves=list();queue=list();letters=list("A","B","C","D","E","F","G","H")
	num;mob/turn;obj/active;log
turf
	name="";icon='b.dmi';board
		light
			icon_state="light1";New()
				..();icon_state="light[rand(1,5)]"
		dark
			icon_state="dark1";New()
				..();icon_state="dark[rand(1,5)]"
		New()
			name="[letters[src.x-2]][src.y-3]"
		Click()
			if(usr==turn)
				for(var/m in moves)
					if(m=="[src.x],[src.y],[src.z]")
						for(var/I in usr.client.images)
							del I
						log+="<li> <b>[usr.key]</b> moved from [letters[active.x-2]][active.y-3] to [letters[src.x-2]][src.y-3]";showLog();moves=new /list;step(active, get_dir(active,src));if(active.y==4 || active.y==11)
							world<<"<b>[usr.key] wins!";world<<'w.wav';log+="<li> <b>[usr.key]</b> wins!";showLog();var/scores[0];scores["[p[(!num)+1]]"]=0;scores["[usr.key]"]=1;byondhub.ReportScores(scores);sleep(20);R();return
						world<<'m.wav';sleep(5);startTurn(!num);break
	bg
		icon_state="bg"
obj
	name="";rect
		icon='b.dmi';icon_state="rect"
	piece
		icon='b.dmi';var/player;density=1;Blue
			icon_state="Bluep";player=1
		red
			icon_state="redp";player=2
		Click()
			if((turn==usr) && ((p[player]==usr.key) || ("[src.x],[src.y],[src.z]" in moves)))
				if("[src.x],[src.y],[src.z]" in moves)
					moves=new/list;for(var/I in usr.client.images)
						del I
					log+="<li> <b>[usr.key]</b> captured a piece at [letters[src.x-2]][src.y-3] from [letters[active.x-2]][active.y-3]";showLog();active.x=src.x;active.y=src.y;if(active.y==4 || active.y==11)
						world<<"<b>[usr.key] wins!";world<<'w.wav';log+="<li> <b>[usr.key]</b> moved to [letters[src.x-2]][src.y-3] from [letters[active.x-2]][active.y-3]";showLog();var/scores[0];scores["[usr.key]"]=1;scores["[p[(!num)+1]]"]=0;byondhub.ReportScores(scores);sleep(20);R();return
					world<<'c.wav';sleep(5);startTurn(!num);del src;return
				moves=new/list;for(var/image/I in usr.client.images)
					del I
				var/list/dirs=list(NORTH,NORTHEAST,NORTHWEST);if(player==2)
					dirs=list(SOUTH,SOUTHEAST,SOUTHWEST)
				for(var/i=1 to 3)
					var/turf/T=get_step(src,dirs[i]);if(istype(T,/turf/board))
						if(T.Enter(src))
							var/image/I=image('b.dmi',T,icon_state="rect");usr<<I;moves +="[T.x],[T.y],[T.z]"
						else if(i!=1)
							switch(player)
								if(1)
									var/B=locate(/obj/piece/red) in T;if(B)
										var/image/I=image('b.dmi',T,icon_state="rect");usr<<I;moves +="[T.x],[T.y],[T.z]"
								if(2)
									var/W=locate(/obj/piece/Blue) in T;if(W)
										var/image/I=image('b.dmi',T,icon_state="rect");usr<<I;moves +="[T.x],[T.y],[T.z]"
				if(!moves.len)
					usr<<'n.wav'
				else
					var/image/I=image('b.dmi',src,icon_state="rect");usr<<I;active=src
			else
				usr<<"<b>You are not authorized to move that piece at this time.</b>"
world
	New()
		..();var/list
			letters=list("A","B","C","D","E","F","G","H");numbers=list("1","2","3","4","5","6","7","8")
		for(var/i=1 to letters.len)
			var/dmifont/MSSansSerif24pt/lable=new
			var/obj
				L=new;N=new
			lable.QuickText(L,letters[i],,1,,,,justify=DF_JUSTIFY_CENTER);L.loc=locate(i+2,3,1);lable.QuickText(N,numbers[i],,1,,,,justify=DF_JUSTIFY_CENTER);N.loc=locate(2,i+3,1)
		R()
mob
	Login()
		..();usr<<"<b><center><font size=6>BREAKTHROUGH</font></center>";world<<"<b>[usr.key] has connected!"
	Logout()
		..();world<<"<b>[usr.key] has disconnected!";if((usr.key in p) && (p.len==2))
			world<<"<b>[usr.key] resigns!";log+="<li> <b>[usr.key]</b> resigns!";showLog();var/scores[0];scores["[src.key]"]=0;scores["[p[p.Find(src.key)==1?2:1]]"]=1;byondhub.ReportScores(scores);R()
		else if(usr.key in queue)
			queue-=usr.key;world<<"<b>[usr.key] has left the player queue!"
		else if((usr.key in p)&&(p.len==1))
			world<<"<b>[usr.key] has left the player queue!";del objects[p.Find(usr.key)];p-=usr.key
		del src
	verb
		Say(t as text)
			if(t)
				world<<"<b>[usr.key]</b>:  [censor_html(t)]"
		Who()
			for(var/mob/M in world)
				usr<<M.key
		viewLog()
			set name="View Log";usr<<browse(log)
		Rules()
			usr<<browse("<b><center>Rules of Breakout:</b></center><br><br>Each player starts with 16 pieces, placed in the two rows nearest their side.  On a player's turn, they can move any one piece forward or forward-diagonally, and they can capture an opposing piece forward-diagonally.  The winner is the first player to place a piece at the extreme end of the board from where they start.  Good luck!")

		JoinGame()
			set name="Join Queue";if(p.len >= 2)
				if(!(usr.key in queue))
					world<<"<b>[usr.key] is [queue.len+1]\th in the queue!";queue+=usr.key;addPlayingVerbs();return
			else
				addPlayingVerbs();aP(usr, p.len+1)
		TALV()
			set name="Toggle Auto-Log Viewing";usr.V=!usr.V;usr<<"Now [(usr.V)?(null):("<b>not</b> ")]automatically viewing the log."
	playing
		verb
			LeaveGame()
				set name="Resign";if((p.len==2) && (usr.key in p))
					switch(alert("Are you sure you wish to resign?",,"Yes","No"))
						if("Yes")
							world<<"<b>[usr.key] resigns!";log+="<li><b>[usr.key]</b> resigned!";showLog();var/scores[0];scores["[src.key]"]=0;scores["[p[p.Find(src.key)==1?2:1]]"]=1;byondhub.ReportScores(scores);R()
						else
							return
				else
					world<<"<b>[usr.key] has left the player queue!";if(!(usr.key in queue))
						del objects[p.Find(usr.key)];p-=usr.key;usr.removePlayingVerbs()
					else
						queue-=usr.key;usr.removePlayingVerbs()
proc
	startGame()
		log="";world<<"<center><b>[p[1]] (Blue) vs. [p[2]] (Red)</b><br>has begun!";log+="<center><b>[p[1]] (Blue) vs. [p[2]] (Red)</b><br></center>";startTurn(0)
	startTurn(who,movement)
		if(movement)
			step(active, movement)
		active=null;num=who;for(var/mob/M in world)
			if(M.key==p[who+1])
				if(p.len==2)
					world<<"<b>[who?"<font color=red>":"<font color=blue>"]It is [M.key]'s turn.";M<<'d.wav';turn=M
	aP(mob/M)
		var
			dmifont/Almagro18pt/lable=new
		var/obj/O=new()
		lable.QuickText(O,M.key,"#000",,,,,justify=DF_JUSTIFY_CENTER);if(!p.len)
			O.loc=locate(6,1,1);p+=M.key;objects[1]=O;world<<"[M.key] is playing as <b><font color=blue>blue</font></b>.";M.addPlayingVerbs()
		else
			O.loc=locate(6,13,1);p+=M.key;objects[2]=O;usr<<"[M.key] is playing as <b><font color=red>red</font></b>.";M.addPlayingVerbs();startGame()
	R()
		p.len=0
		for(var/obj/piece/Blue/B in world)
			del B
		for(var/obj/piece/red/R in world)
			del R
		for(var/mob/M in world)
			M.removePlayingVerbs()
		for(var/i=4 to 5)
			for(var/j=3 to 10)
				var/obj/piece/Blue/B=new;B.loc=locate(j,i,1)
		for(var/i=10 to 11)
			for(var/j=3 to 10)
				var/obj/piece/red/B=new;B.loc=locate(j,i,1)
		for(var/o in objects)
			del o
		for(var/mob/M in world)
			for(var/i in M.client.images)
				del i
		active=null;num=null;turn=null;p=new/list;for(var/i=1 to 2)
			if(i <= queue.len)
				for(var/mob/M in world)
					if(M.key==queue[i])
						aP(M)
		for(var/i=1 to 2)
			if(!queue.len) break;queue-=queue[1]
	showLog()
		for(var/mob/M in world)
			if(M.V)
				M<<browse(log)