if set -l nvim_path (bob which 2>/dev/null)
  set -gx EDITOR $nvim_path
else
  set -gx EDITOR nvim
end
set -gx SUDO_EDITOR $EDITOR

set -gx POETRY_VIRTUALENVS_IN_PROJECT true
