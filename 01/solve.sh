echo "Most common"
sort $1 | uniq -c | sort | tail
echo "Least common"
sort $1 | uniq -c | sort | head
