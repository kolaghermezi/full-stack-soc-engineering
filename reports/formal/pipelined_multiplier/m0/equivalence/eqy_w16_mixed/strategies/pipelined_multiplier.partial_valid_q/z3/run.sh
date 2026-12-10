STATUS=ERROR
sby -f pipelined_multiplier.partial_valid_q.sby > /dev/null && STATUS=$(awk '{print $1}' pipelined_multiplier.partial_valid_q/status)
echo $STATUS > status
case $STATUS in
    PASS)
        echo "Proved equivalence of partition 'pipelined_multiplier.partial_valid_q' using strategy 'z3'"
    ;;
    FAIL)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.partial_valid_q' using strategy 'z3': partitions not equivalent"
    ;;
    UNKNOWN)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.partial_valid_q' using strategy 'z3': equivalence unknown"
    ;;
    TIMEOUT)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.partial_valid_q' using strategy 'z3': timeout"
    ;;
    *)
        cat pipelined_multiplier.partial_valid_q/ERROR 2> /dev/null
        echo "Execution of strategy 'z3' on partition 'pipelined_multiplier.partial_valid_q' encountered an error."
        echo "More details can be found in 'reports/formal/pipelined_multiplier/m0/equivalence/eqy_w16_mixed/strategies/pipelined_multiplier.partial_valid_q/z3/pipelined_multiplier.partial_valid_q/logfile.txt'."
        exit 1
    ;;
esac
exit 0

