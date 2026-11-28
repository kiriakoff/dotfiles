-- Правила определения filetype, которых нет в комплекте nvim.
-- Без этого плейбуки Ansible были бы просто 'yaml' и ansiblels не подключился бы.
-- ВАЖНО: nvim оборачивает каждый pattern в якоря ^...$ — правило должно описывать
-- ВЕСЬ путь (как autocmd-паттерны). Поэтому в начале стоит .*, а свой '$' в конце
-- писать не нужно.
vim.filetype.add({
  pattern = {
    ['.*%.ansible%.ya?ml'] = 'yaml.ansible', -- файлы вида *.ansible.yml / *.ansible.yaml
    ['.*playbooks/.*%.ya?ml'] = 'yaml.ansible', -- <проект>/playbooks/*.yml
    ['.*roles/[^/]+/tasks/.*%.ya?ml'] = 'yaml.ansible', -- роли: tasks/ handlers/
    ['.*roles/[^/]+/handlers/.*%.ya?ml'] = 'yaml.ansible', -- defaults/ vars/ meta/
    ['.*roles/[^/]+/defaults/.*%.ya?ml'] = 'yaml.ansible',
    ['.*roles/[^/]+/vars/.*%.ya?ml'] = 'yaml.ansible',
    ['.*roles/[^/]+/meta/.*%.ya?ml'] = 'yaml.ansible',
  },
})
