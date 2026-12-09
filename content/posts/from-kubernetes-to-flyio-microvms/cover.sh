#!/usr/bin/env bash
# Paper-collage cover for content/posts/from-kubernetes-to-flyio-microvms/
# Rebuilt from the same composition as featured.jpg (v1): black three-tower castle
# on a slab, dashed blue arc with the single red block, three thin slabs (two grey,
# one blue) with three kernel holes each, grey table strip, blue bottom band.
# v2 changes: (a) background figures (grain + watermark motifs) read more,
#             (b) more filler objects in the lower band.
set -euo pipefail

OUT="${1:-$(dirname "$0")/featured.jpg}"
W=600; H=338
TMP="$(mktemp -d)"; [ -n "${KEEP:-}" ] && echo "TMP=$TMP" || trap 'rm -rf "$TMP"' EXIT

IVORY='#e6dcc3'          # paper background
INK_DARK='#b3a274'       # watermark motif, darker than the paper
INK_LIGHT='#f3ebd8'      # watermark motif, emboss highlight
BLACK='#171a1d'; BLACK_E='#0a0c0e'
DGREY='#6e7375'; DGREY_E='#565b5d'
MGREY='#a0a4a2'; MGREY_E='#868b89'
SGREY='#b0b4b4'; SGREY_E='#94999a'
LGREY='#c3c7c6'
BLUE='#2f6fd0'; BLUE_E='#1f5099'
BLUE2='#3f7fdc'; BLUE3='#245fb8'
LBLUE='#7fa8e0'; LBLUE_E='#5b84bd'
RED='#cf3232'; RED_E='#9d2020'; RED2='#8d1f1f'
BG_HOLE='#d7cbaf'; BG_HOLE_E='#bfb294'

# ---------------------------------------------------------------- background
# base paper + fibre grain (fine) + soft mottling (coarse). The noise is turned
# into a near-white multiplier so the paper keeps its warm hue while the fibre
# and the larger mottling become visible (v1 background: std 2.5, invisible).
convert -size ${W}x${H} xc:"$IVORY" \
  \( -seed 4242 -size ${W}x${H} xc:gray50 +noise Gaussian -blur 0x0.9 -normalize \
     -function polynomial 0.09,0.95 \) -compose Multiply -composite \
  \( -seed 77 -size ${W}x${H} xc:gray50 +noise Gaussian -blur 0x12 -normalize \
     -function polynomial 0.05,0.96 \) -compose Multiply -composite \
  "$TMP/bg_plain.png"

# watermark motifs on a transparent layer: shadow copy + highlight copy, offset by
# one pixel -> an embossed, clearly readable repeat (v1 was almost invisible).
mstr_dark=""; mstr_light=""
motif() { # $1=shape $2=x $3=y $4=r $5=color  -> echoes one MVG clause
  local s="$1" x="$2" y="$3" r="$4" c="$5"
  case "$s" in
    ring)  printf " fill none stroke '%s' stroke-width 1.4 circle %d,%d %d,%d;" "$c" "$x" "$y" $((x+r)) "$y" ;;
    dot)   printf " fill '%s' stroke none circle %d,%d %d,%d;" "$c" "$x" "$y" $((x+r)) "$y" ;;
    sq)    printf " fill none stroke '%s' stroke-width 1.3 rectangle %d,%d %d,%d;" "$c" $((x-r)) $((y-r)) $((x+r)) $((y+r)) ;;
    star)  printf " fill '%s' stroke none polygon %d,%d %d,%d %d,%d %d,%d %d,%d %d,%d %d,%d %d,%d;" "$c" \
             "$x" $((y-r)) $((x+2)) $((y-1)) $((x+r)) "$y" $((x+2)) $((y+1)) \
             "$x" $((y+r)) $((x-2)) $((y+1)) $((x-r)) "$y" $((x-2)) $((y-1)) ;;
    dash)  printf " fill '%s' stroke none roundrectangle %d,%d %d,%d 1,1;" "$c" $((x-r)) $((y-1)) $((x+r)) $((y+1)) ;;
  esac
}
shapes=(ring dot sq star dash dot ring sq ring dot dash sq)
i=0
for row in $(seq 0 9); do
  y=$((16 + row*34)); off=$(( (row % 2) * 20 ))
  for col in $(seq 0 9); do
    x=$((14 + col*62 + off)); [ "$x" -gt $((W+10)) ] && continue
    jx=$(( (i*37 % 11) - 5 )); jy=$(( (i*23 % 9) - 4 ))
    s=${shapes[$((i % ${#shapes[@]}))]}
    case "$s" in ring) r=6 ;; dot) r=3 ;; sq) r=3 ;; star) r=4 ;; dash) r=5 ;; esac
    mstr_dark+=$(motif "$s" $((x+jx)) $((y+jy)) "$r" "$INK_DARK")
    mstr_light+=$(motif "$s" $((x+jx-1)) $((y+jy-1)) "$r" "$INK_LIGHT")
    i=$((i+1))
  done
done
convert -size ${W}x${H} xc:none -draw "$mstr_dark"  "$TMP/m_dark.png"
convert -size ${W}x${H} xc:none -draw "$mstr_light" "$TMP/m_light.png"
convert "$TMP/bg_plain.png" \
  "$TMP/m_light.png" -compose Over -composite \
  "$TMP/m_dark.png"  -compose Over -composite \
  -blur 0x0.25 \
  "$TMP/bg.png"

echo "stage: background done"
identify -format "bg %wx%h %b\n" "$TMP/bg.png"
for g in "120x50+20+10" "120x50+450+10"; do
  echo -n "  patch $g mean/std: "
  convert "$TMP/bg.png" -crop $g +repage -colorspace gray -format "%[fx:mean*255] %[fx:standard_deviation*255]\n" info:
done


# ---------------------------------------------------------------- foreground
# Every paper piece is drawn as: a soft drop shadow (offset 2,3, same direction
# for all) and then the piece itself with its thin darker cut edge.
FG=""
sh() { FG+=$(printf " fill 'rgba(64,54,38,0.30)' stroke none roundrectangle %d,%d %d,%d %d,%d; " \
        $(($1+2)) $(($2+3)) $(($3+2)) $(($4+3)) "$5" "$5"); }
piece() { # x1 y1 x2 y2 radius fill stroke
  sh "$1" "$2" "$3" "$4" "$5"
  FG+=$(printf " fill '%s' stroke '%s' stroke-width 1 roundrectangle %d,%d %d,%d %d,%d; " \
        "$6" "$7" "$1" "$2" "$3" "$4" "$5" "$5")
}

# table strip across the whole scene
piece 0 257 600 271 1 "$MGREY" "$MGREY_E"
# dark grey foundation under the castle
piece 16 240 246 257 1 "$DGREY" "$DGREY_E"

# three black towers with merlons
for t in "56 159 98 240 10 16" "104 91 168 240 16 24" "174 167 214 240 10 16"; do
  set -- $t
  x1=$1; y1=$2; x2=$3; y2=$4; mw=$5; step=$6
  piece $x1 $y1 $x2 $y2 1 "$BLACK" "$BLACK_E"
  x=$x1
  while [ $((x+mw)) -le "$x2" ]; do
    piece $x $((y1-9)) $((x+mw)) "$y1" 1 "$BLACK" "$BLACK_E"
    x=$((x+step))
  done
done

# window slots cut through the black paper
for w in "66 176" "66 204" "118 104" "118 138" "118 172" "184 184" "184 212"; do
  set -- $w
  FG+=$(printf " fill '%s' stroke '%s' stroke-width 1 roundrectangle %d,%d %d,%d 1,1; " \
        "$BG_HOLE" "$BG_HOLE_E" "$1" "$2" $(($1+9)) $(($2+12)))
done

# dashed blue ribbon: an arc from the castle to the slabs
awk 'BEGIN{
  for(i=0;i<13;i++){
    a0=221.4+i*(97.2/13); a1=a0+(97.2/13)*0.52;
    pi=3.14159265358979; r=3.14159265358979/180;
    x1=300+80*cos(a0*r); y1=278+80*sin(a0*r);
    x2=300+80*cos(a1*r); y2=278+80*sin(a1*r);
    printf " fill none stroke '\''%s'\'' stroke-width 6.5 stroke-linecap round line %.1f,%.1f %.1f,%.1f; ", ENVIRON["RIPPLE"]?ENVIRON["RIPPLE"]:"#2f6fd0", x1,y1,x2,y2
  }
}' > "$TMP/dashes.mvg"
FG+=$(cat "$TMP/dashes.mvg")

# the single red block, in transit at the top of the arc
piece 291 190 309 207 1 "$RED" "$RED_E"
FG+=$(printf " fill '%s' stroke none rectangle 297,196 303,202; " "$RED2")

convert -size ${W}x${H} xc:none -draw "$FG" "$TMP/fg_base.png"

# three thin slabs on the right: two grey, one blue, each with three kernel holes
SL=""
slab() { # x1 y1 x2 y2 fill stroke
  SL+=$(printf " fill 'rgba(64,54,38,0.30)' stroke none roundrectangle %d,%d %d,%d 1,1; " \
        $(($1+2)) $(($2+3)) $(($3+2)) $(($4+3)))
  SL+=$(printf " fill '%s' stroke '%s' stroke-width 1 roundrectangle %d,%d %d,%d 1,1; " \
        "$5" "$6" "$1" "$2" "$3" "$4")
}
slab  0  4 176 20 "$SGREY"  "$SGREY_E"
slab  0 46 176 62 "$SGREY"  "$SGREY_E"
slab  6 104 164 122 "$BLUE" "$BLUE_E"
for row in "11" "53" "112"; do
  for cx in 18 40 62; do
    SL+=$(printf " fill '%s' stroke '%s' stroke-width 1 circle %d,%d %d,%d; " \
         "$BG_HOLE" "$BG_HOLE_E" "$cx" "$row" $((cx+3)) "$row")
  done
done
convert -size 220x140 xc:none -draw "$SL" -background none -rotate -1.4 "$TMP/slabs.png"

echo "stage: foreground done"
identify -format "fg %wx%h %b\n" "$TMP/fg_base.png"
convert "$TMP/fg_base.png" "$TMP/slabs.png" -geometry +358+140 -compose Over -composite "$TMP/fg.png"
identify -format "fg+slabs %wx%h\n" "$TMP/fg.png"



# ---------------------------------------------------------------- bottom band
# The blue overlapping rounds of the ground, then the filler objects of v2:
# waves, pebbles, little containers, leaves and dots. They are scattered at an
# uneven rhythm on purpose — enough to give a crowd along the bottom, never a
# uniform wall, and all of them muted so the red block keeps the eye.
BAND=""
SHD='rgba(64,54,38,0.22)'          # small pieces: a lighter, closer shadow
crumb() { # cx cy r fill   (round paper dot)
  BAND+=$(printf " fill '%s' stroke none circle %d,%d %d,%d; " "$SHD" \
          $(($1+1)) $(($2+2)) $(($1+$3+1)) $(($2+2)))
  BAND+=$(printf " fill '%s' stroke 'rgba(0,0,0,0.12)' stroke-width 1 circle %d,%d %d,%d; " \
          "$4" "$1" "$2" $(($1+$3)) "$2")
}
pebble() { # cx cy rx ry fill
  BAND+=$(printf " fill '%s' stroke none ellipse %d,%d %d,%d 0,360; " "$SHD" \
          $(($1+1)) $(($2+2)) "$3" "$4")
  BAND+=$(printf " fill '%s' stroke 'rgba(0,0,0,0.12)' stroke-width 1 ellipse %d,%d %d,%d 0,360; " \
          "$5" "$1" "$2" "$3" "$4")
}
leaf() { # cx cy a b angle fill -- a rotated almond (MVG's ellipse cannot be rotated)
  local pts shs
  pts=$(awk -v cx="$1" -v cy="$2" -v a="$3" -v b="$4" -v rot="$5" 'BEGIN{
    pi=3.14159265358979; c=cos(rot*pi/180); s=sin(rot*pi/180);
    for(i=0;i<18;i++){ t=2*pi*i/18; x=a*cos(t); y=b*sin(t);
      printf "%d,%d ", cx + x*c - y*s, cy + x*s + y*c } }')
  shs=$(awk -v cx="$(($1+1))" -v cy="$(($2+2))" -v a="$3" -v b="$4" -v rot="$5" 'BEGIN{
    pi=3.14159265358979; c=cos(rot*pi/180); s=sin(rot*pi/180);
    for(i=0;i<18;i++){ t=2*pi*i/18; x=a*cos(t); y=b*sin(t);
      printf "%d,%d ", cx + x*c - y*s, cy + x*s + y*c } }')
  BAND+=$(printf " fill '%s' stroke none polygon %s; " "$SHD" "$shs")
  BAND+=$(printf " fill '%s' stroke 'rgba(0,0,0,0.12)' stroke-width 1 polygon %s; " "$6" "$pts")
}
cup() { # x y w h fill inner -- a little paper container open on top
  BAND+=$(printf " fill '%s' stroke none polygon %d,%d %d,%d %d,%d %d,%d; " "$SHD" \
          $(($1+1)) $(($2+2)) $(($1+$3+1)) $(($2+2)) $(($1+$3-2)) $(($2+$4+2)) $(($1+2)) $(($2+$4+2)))
  BAND+=$(printf " fill '%s' stroke 'rgba(0,0,0,0.14)' stroke-width 1 polygon %d,%d %d,%d %d,%d %d,%d; " \
          "$5" "$1" "$2" $(($1+$3)) "$2" $(($1+$3-3)) $(($2+$4)) $(($1+3)) $(($2+$4)))
  BAND+=$(printf " fill '%s' stroke none roundrectangle %d,%d %d,%d 1,1; " \
          "$6" $(($1+3)) $(($2+3)) $(($1+$3-3)) $(($2+7)))
}
wave() { # x y width stroke  -- a paper wave: half arcs, crest up, crest down
  local x=$1 y=$2 w=$3 c=$4 k
  local h=$((w/6))
  for k in 0 1 2; do
    local cx=$((x + k*(w/3) + w/6))
    local s0=180 e0=360
    [ $((k % 2)) -eq 1 ] && s0=0 && e0=180
    BAND+=$(printf " fill none stroke 'rgba(64,54,38,0.18)' stroke-width 4 ellipse %d,%d %d,%d %d,%d; " \
            $((cx+1)) $((y+2)) $((w/6)) "$h" "$s0" "$e0")
    BAND+=$(printf " fill none stroke '%s' stroke-width 4 ellipse %d,%d %d,%d %d,%d; " \
            "$c" "$cx" "$y" $((w/6)) "$h" "$s0" "$e0")
  done
}

# ground row: overlapping blue rounds of uneven size
i=0
for x in 4 19 33 48 63 77 91 106 120 135 150 164 179 194 209 223 238 253 268 \
         282 297 312 327 341 356 371 386 400 415 430 445 459 474 489 504 518 \
         533 548 562 577 592 605; do
  r=$(( 10 + (i*7 % 7) )); cy=$(( 330 + (i*5 % 5) ))
  case $((i % 3)) in 0) c=$BLUE ;; 1) c=$BLUE2 ;; 2) c=$BLUE3 ;; esac
  dotsh_c=$c
  BAND+=$(printf " fill '%s' stroke none circle %d,%d %d,%d; " "$c" "$x" "$cy" $((x+r)) "$cy")
  i=$((i+1))
done
# a second, sparser row behind, for depth
for t in "26 319 12" "118 316 11" "232 322 13" "352 315 11" "466 321 12" "566 317 12"; do
  set -- $t
  BAND+=$(printf " fill '%s' stroke none circle %d,%d %d,%d; " "$BLUE3" "$1" "$2" $(($1+$3)) "$2")
done
# --- filler objects, unevenly spaced across the band
wave  22 306 80 "$LBLUE"
wave 484 302 78 "$LBLUE"

pebble  96 288 10 7  "$SGREY"
pebble 122 312  8 6  "$DGREY"
pebble 298 292 10 7  "$LGREY"
pebble 372 314 11 8  "$DGREY"
pebble 548 310  9 6  "$SGREY"

cup 166 300 20 15 "$SGREY" "$LBLUE"
cup 432 306 19 14 "$LGREY" "$LBLUE"

leaf 238 306 12 5 20  "$SGREY"
leaf 344 292 12 5 200 "$LBLUE"
leaf 518 316 11 5 240 "$LBLUE"

crumb 264 288 5 "$BLUE2"
crumb 292 318 5 "$LBLUE"
crumb  66 292 4 "$SGREY"
crumb 404 290 5 "$LBLUE"
crumb 572 320 5 "$SGREY"

convert -size ${W}x${H} xc:none -draw "$BAND" "$TMP/band.png"

echo "stage: band done"

# ---------------------------------------------------------------- assemble
convert "$TMP/bg.png" \
  "$TMP/band.png"   -compose Over -composite \
  "$TMP/fg_base.png" -compose Over -composite \
  "$TMP/slabs.png"  -geometry +358+140 -compose Over -composite \
  -depth 8 -strip -quality 86 "$OUT"
echo "wrote $OUT"
identify "$OUT"
