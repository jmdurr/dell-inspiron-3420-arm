
#!/bin/bash
set -e

MODE="${1:-speaker}"

mix()
{
    amixer -c 0 cset name="$1" "$2" >/dev/null
}

case "$MODE" in
    speaker|headphone) ;;
    *)
        echo "Usage: $0 {speaker|headphone}"
        exit 1
        ;;
esac

# --------------------------------------------------
# Disable all playback backends before changing routes.
# --------------------------------------------------

mix 'SLIMBUS_0_RX Audio Mixer MultiMedia1' off
mix 'SLIMBUS_1_RX Audio Mixer MultiMedia1' off
mix 'SLIMBUS_2_RX Audio Mixer MultiMedia1' off

# Disable physical outputs.
mix 'Headphone Jack Switch' off
mix 'Headset Mic Switch' off

mix 'SpkrLeft DAC Switch' off
mix 'SpkrRight DAC Switch' off

# --------------------------------------------------
# Clear all SLIMbus receiver assignments.
# --------------------------------------------------

for n in 0 1 2 3 4 5 6 7; do
    mix "SLIM RX$n MUX" ZERO
done

# --------------------------------------------------
# Clear headphone and speaker interpolator paths.
# --------------------------------------------------

for n in 1 2 7 8; do
    mix "RX INT${n}_1 MIX1 INP0" ZERO
    mix "RX INT${n}_1 MIX1 INP1" ZERO
    mix "RX INT${n}_1 MIX1 INP2" ZERO
    mix "RX INT${n}_1 INTERP" ZERO
    mix "RX INT${n}_2 MUX" ZERO
    mix "RX INT${n}_2 INTERP" ZERO
done

# Disable unused inputs.
mix 'IIR0 INP0 MUX' ZERO
mix 'IIR0 INP0 Volume' 84
mix 'DMIC MUX0' ZERO

# --------------------------------------------------
# Speaker configuration
# --------------------------------------------------

if [ "$MODE" = "speaker" ]; then

    # SLIMBUS_2_RX, shared channels 192/193.
    mix 'SLIM RX0 MUX' AIF1_PB
    mix 'SLIM RX1 MUX' AIF1_PB

    # Left speaker.
    mix 'RX INT7_1 MIX1 INP0' RX0
    mix 'RX INT7_1 INTERP' 'RX INT7_1 MIX1'

    # Right speaker.
    mix 'RX INT8_1 MIX1 INP0' RX1
    mix 'RX INT8_1 INTERP' 'RX INT8_1 MIX1'

    # Speaker companders.
    mix 'COMP7 Switch' on
    mix 'COMP8 Switch' on

    # Preserve tested speaker gains.
    mix 'RX7 Digital Volume' 44
    mix 'RX8 Digital Volume' 44
    mix 'RX7 Mix Digital Volume' 84
    mix 'RX8 Mix Digital Volume' 84

    # Enable both WSA8815 amplifiers.
    for side in SpkrLeft SpkrRight; do
        mix "$side COMP Switch" on
        mix "$side BOOST Switch" on
        mix "$side VISENSE Switch" off
        mix "$side PA Volume" 0
        mix "$side DAC Switch" on
    done

    # Enable backend last.
    mix 'SLIMBUS_2_RX Audio Mixer MultiMedia1' on

    echo "Speaker playback configured."

# --------------------------------------------------
# Headphone configuration
# --------------------------------------------------

else

    # Disable speaker amplifiers.
    for side in SpkrLeft SpkrRight; do
        mix "$side DAC Switch" off
        mix "$side COMP Switch" off
        mix "$side BOOST Switch" off
        mix "$side VISENSE Switch" off
    done

    mix 'COMP7 Switch' off
    mix 'COMP8 Switch' off

    # SLIMBUS_1_RX, shared channels 129/130.
    mix 'SLIM RX2 MUX' AIF2_PB
    mix 'SLIM RX3 MUX' AIF2_PB

    # Left headphone.
    mix 'RX INT1_1 MIX1 INP0' RX2
    mix 'RX INT1_1 INTERP' 'RX INT1_1 MIX1'
    mix 'RX INT1 DEM MUX' CLSH_DSM_OUT

    # Right headphone.
    mix 'RX INT2_1 MIX1 INP0' RX3
    mix 'RX INT2_1 INTERP' 'RX INT2_1 MIX1'
    mix 'RX INT2 DEM MUX' CLSH_DSM_OUT

    # Conservative initial headphone volume.
    mix 'RX1 Digital Volume' 44
    mix 'RX2 Digital Volume' 44
    mix 'RX1 Mix Digital Volume' 84
    mix 'RX2 Mix Digital Volume' 84

    mix 'HPHL Volume' 24
    mix 'HPHR Volume' 24

    mix 'Headphone Jack Switch' on

    # Enable backend last.
    mix 'SLIMBUS_1_RX Audio Mixer MultiMedia1' on

    echo "Headphone playback configured."

fi

