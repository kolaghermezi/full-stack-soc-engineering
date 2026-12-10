STATUS=ERROR
sby -f pipelined_multiplier.b_high_extended.14.sby > /dev/null && STATUS=$(awk '{print $1}' pipelined_multiplier.b_high_extended.14/status)
echo $STATUS > status
case $STATUS in
    PASS)
        echo "Proved equivalence of partition 'pipelined_multiplier.b_high_extended.14' using strategy 'pdr'"
    ;;
    FAIL)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.b_high_extended.14' using strategy 'pdr': partitions not equivalent"
    ;;
    UNKNOWN)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.b_high_extended.14' using strategy 'pdr': equivalence unknown"
    ;;
    TIMEOUT)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.b_high_extended.14' using strategy 'pdr': timeout"
    ;;
    *)
        cat pipelined_multiplier.b_high_extended.14/ERROR 2> /dev/null
        echo "Execution of strategy 'pdr' on partition 'pipelined_multiplier.b_high_extended.14' encountered an error."
        echo "More details can be found in 'reports/formal/pipelined_multiplier/m0/equivalence/eqy_w32/strategies/pipelined_multiplier.b_high_extended.14/pdr/pipelined_multiplier.b_high_extended.14/logfile.txt'."
        exit 1
    ;;
esac
exit 0

