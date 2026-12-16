#!/bin/bash -x

py_version=3.11
shell=$(ps -p $$ -o comm=)
arch=$(uname -m)

while [ ! $# -eq 0 ]; do
  case "$1" in
    --python_version)
      if [ "$2" ]; then
  py_version=$2
  shift
      else
  echo "Please fill the Python version"
  exit 1
      fi
      ;;
  esac
  shift
done

echo "Initialize the workflow setup on compute node"

echo "========================================"
echo "Install vPSIJ Updater with host Python"
pip install "git+https://github.com/kira42310/vPSIJ_updater" --no-cache-dir --force

echo "========================================"
echo "Check Python UV command"
if ! command -v uv > /dev/null 2>&1; then
  echo "UV does not exist. Installing UV!!!!"
  bash uv_install.sh
  echo "Load UV to the environment"
  if [ -f $HOME/.${shell}rc ]; then
    . $HOME/.${shell}rc
  elif [ -f $HOME/.${shell}_profile ]; then
    . $HOME/.${shell}_profile
  else
    . "$HOME/.uv/uv_${arch}/env"
  fi
  echo "If you want to use UV with other shell, please modify the RC files or load the UV before using the system"
else
  echo "UV: existed"
fi

echo "========================================"
echo "Create Virtual Environment for Server"
env_dir="${HOME}/workflow_env"
compute_dir="${env_dir}/wf_compute"
compute_bin="${compute_dir}/bin"
activate_bin="${compute_bin}/activate"
(cd $(echo $env_dir | tr -d '\r')  && uv venv --python $py_version wf_compute )

echo "========================================"
echo "Install environment for compute node"
#export VIRTUAL_ENV=$compute_dir
. $(echo $activate_bin | tr -d '\r' )
uv pip install cloudpickle --no-cache-dir
uv pip install "git+https://github.com/kira42310/vPSIJ_updater" --no-cache-dir

echo "==================== Initilize Fugaku Successful ===================="
