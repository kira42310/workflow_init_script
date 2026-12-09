#!/bin/bash

arch=$(uname -m)
shell=$(ps -p $$ -o comm=)

dir="$HOME/.uv/uv_$arch"
rc_file="$HOME/.${shell}rc"
profile_file="$HOME/.${shell}_profile"
env_file="\"\$HOME/.uv/uv_${arch}/env\""

if [ -f $dir/uv ]; then
  echo "UV $arch architecture already existed"
  echo "Exit UV installation!!!!"
  exit 0
fi

curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=$dir sh

if [ -f $rc_file ]; then
  echo "Modify the $rc_file"
  if grep -q ". $env_file" $rc_file; then
    sed -i "\|. ${env_file}|d" $rc_file
  fi
  cat <<EOF >> $rc_file
if [ \$(uname -m) = '$arch' ]; then
  . $env_file
fi

EOF
fi

if [ -f $profile_file ]; then
  echo "Modify the $profile_file"
  if grep -q ". $env_file" $profile_file; then
    sed -i "\|. ${env_file}|d" $profile_file
  fi
  cat <<EOF >> $profile_file
if [ \$(uname -m) = '$arch' ]; then
  . $env_file
fi

EOF
fi
