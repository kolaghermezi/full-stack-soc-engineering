STATUS=ERROR
sby -f pipelined_multiplier.out_valid.sby > /dev/null && STATUS=$(awk '{print $1}' pipelined_multiplier.out_valid/status)
echo $STATUS > status
case $STATUS in
    PASS)
        echo "Proved equivalence of partition 'pipelined_multiplier.out_valid' using strategy 'pdr'"
    ;;
    FAIL)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.out_valid' using strategy 'pdr': partitions not equivalent"
    ;;
    UNKNOWN)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.out_valid' using strategy 'pdr': equivalence unknown"
    ;;
    TIMEOUT)
        echo "Could not prove equivalence of partition 'pipelined_multiplier.out_valid' using strategy 'pdr': timeout"
    ;;
    *)
        cat pipelined_multiplier.out_valid/ERROR 2> /dev/null
        echo "Execution of strategy 'pdr' on partition 'pipelined_multiplier.out_valid' encountered an error."
        echo "More details can be found in 'reports/formal/pipelined_multiplier/m0/equivalence/eqy_w16_mixed/strategies/pipelined_multiplier.out_valid/pdr/pipelined_multiplier.out_valid/logfile.txt'."
        exit 1
    ;;
esac
exit 0

