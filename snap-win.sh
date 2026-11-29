#!/bin/bash

LAYAOUT=$(cat << EOF
X 30% 30%
EOF
)
echo "[${LAYAOUT}]"

LAYAOUT=$(cat << EOF
30% X 30%
EOF
)

LAYAOUT=$(cat << EOF
30% 30% X
EOF
)

LAYAOUT=$(cat << EOF
X 50%
EOF
)

LAYAOUT=$(cat << EOF
50% X
EOF
)
