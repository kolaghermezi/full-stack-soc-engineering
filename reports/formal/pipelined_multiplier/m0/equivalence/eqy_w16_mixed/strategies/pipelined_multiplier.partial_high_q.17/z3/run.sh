STATUS=ERROR
sby -f pipelined_multiplier.partial_high_q.17.sby > /dev/null && STATUS=$(awk '{print $1}' pipelined_multiplier.partial_high_q.17/status)
echo $STATUS > status
case $STATUS in
    PASS)
        echo "Proved equivalence of partition 'pipelined_multiplier.partial_high_q.17' using strategy 'z3'"
    ;;
    FAIL)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.partial_high_q.17' using strategy 'z3': partitions not equivalent"
    ;;
    UNKNOWN)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.partial_high_q.17' using strategy 'z3': equivalence unknown"
    ;;
    TIMEOUT)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.partial_high_q.17' using strategy 'z3': timeout"
    ;;
    *)
        cat pipelined_multiplier.partial_high_q.17/ERROR 2> /dev/null
        echo "Execution of strategy 'z3' on partition 'pipelined_multiplier.partial_high_q.17' encountered an error."
        echo "More details can be found in 'reports/formal/pipelined_multiplier/m0/equivalence/eqy_w16_mixed/strategies/pipelined_multiplier.partial_high_q.17/z3/pipelined_multiplier.partial_high_q.17/logfile.txt'."
        exit 1
    ;;
esac
exit 0

