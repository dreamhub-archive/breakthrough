/*
	Stands in for two libraries the source #included from the BYOND lib folder and that are not in the archive:
	wizkidd0123.htmlcensor and dantom.hublib. Only what Breakthrough actually calls is here.
 */

/* HTML Censor's censor_html(). Neutralises markup in player chat, which is what the one call site uses it for. */
proc/censor_html(t)
	if(!t)
		return t

	t = replacetext("[t]", "&", "&amp;")
	t = replacetext(t, "<", "&lt;")
	t = replacetext(t, ">", "&gt;")

	return t

/* hublib's global, with the one proc the four call sites reach. Scores went to the BYOND hub, which no longer
 * answers for this game, so this reports nowhere - the game plays, the scoreboard does not. */
byondhub
	proc/ReportScores(scores)
		return

var/byondhub/byondhub = new
