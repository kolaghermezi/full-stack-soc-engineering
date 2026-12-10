STATUS=ERROR
sby -f pipelined_multiplier.b_high_extended.2.sby > /dev/null && STATUS=$(awk '{print $1}' pipelined_multiplier.b_high_extended.2/status)
echo $STATUS > status
case $STATUS in
    PASS)
        echo "Proved equivalence of partition 'pipelined_multiplier.b_high_extended.2' using strategy 'pdr'"
    ;;
    FAIL)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.b_high_extended.2' using strategy 'pdr': partitions not equivalent"
    ;;
    UNKNOWN)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.b_high_extended.2' using strategy 'pdr': equivalence unknown"
    ;;
    TIMEOUT)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.b_high_extended.2' using strategy 'pdr': timeout"
    ;;
    *)
        cat pipelined_multiplier.b_high_extended.2/ERROR 2> /dev/null
        echo "Execution of strategy 'pdr' on partition 'pipelined_multiplier.b_high_extended.2' encountered an error."
        echo "More details can be found in 'reports/formal/pipelined_multiplier/m0/equivalence/eqy_w16_mixed/strategies/pipelined_multiplier.b_high_extended.2/pdr/pipelined_multiplier.b_high_extended.2/logfile.txt'."
        exit 1
    ;;
esac
exit 0

