-------------------------------------
-- Slacker's Addon Depot: ruRU.lua --
-------------------------------------
-- Russian (Russia) localisation
-- Translator(s): ZamestoTV

if GetLocale() ~= "ruRU" then return end
local appName, app = ...
local L = app.locales

-- Core
L.NEW_VERSION_AVAILABLE =                "Доступна более новая версия %s:" -- %s becomes the addon name

L.DEBUG_ENABLED =                        "Режим отладки включен"
L.DEBUG_DISABLED =                       "Режим отладки выключен"
L.INVALID_COMMAND =                      "Неверная команда"

-- Settings
L.VERSION =                              GAME_VERSION_LABEL .. ":" -- "Version"
L.SUPPORT_TEXTLONG1 =                    "Разработка этого аддона требует значительного времени и усилий."
L.SUPPORT_TEXTLONG2 =                    "Пожалуйста, рассмотрите возможность финансовой поддержки разработчика."
L.SUPPORT =                              "Поддержка"
L.BUY_ME_A_COFFEE =                      "Buy Me a Coffee" -- Brand name, if there isn't a localised version, keep it the way it is
L.THANK_YOU =                            "Спасибо!"
L.FEEDBACK_AND_HELP =                    "Отзывы и помощь"
L.DISCORD =                              "Discord" -- Brand name, if there isn't a localised version, keep it the way it is
L.JOIN_DISCORD_SERVER =                  "Присоединяйтесь к Discord-серверу."
L.CTRL_C_COPY =                          "Нажмите Ctrl+C, чтобы скопировать:"
L.LINK_COPIED =                          "Ссылка скопирована в буфер обмена"

L.KEYBINDINGS_AND_SLASH_COMMANDS =       SETTINGS_KEYBINDINGS_LABEL .. " и слэш-команды" -- "Keybindings"
_G["BINDING_NAME_SAD_TOGGLELIST"] =      app.NameShort .. ": Открыть/закрыть список аддона"
L.TOGGLE_ADDON_LIST =                    "Открыть/закрыть список аддона"
L.OPEN_SETTINGS =                        "Открыть настройки"
L.NAME_OR_NUMBER =                       "имя или номер"
L.LOAD_PROFILE =                         "Запросить перезагрузку интерфейса для активации профиля аддона"
L.FORCELOAD_PROFILE =                    "Принудительно перезагрузить интерфейс для активации профиля аддона"
L.APPLY_PROFILES =                       "Применить (повторно) профили входа и перезагрузить"

L.GENERAL =                              GENERAL -- "General"
L.SHOW_MINIMAP_ICON =                    "Показывать иконку у миникарты"
L.SHOW_MINIMAP_ICON_DESC =               "Показывать иконку у миникарты. Если вы отключите её, %s всё равно будет доступен в меню аддонов (Addon Compartment)." -- %s becomes the addon name
L.REPLACE_ADDONS_MENU_BUTTON =           "Заменить кнопку «Модификации»"
L.REPLACE_ADDONS_MENU_BUTTON_DESC =      "Сделать так, чтобы кнопка «Модификации» в главном меню открывала %s."-- %s becomes the addon name

L.ADDON_LIST =                           "Список аддонов"
L.LOAD_OUT_OF_DATE =                     "Загружать устаревшие модификации"
L.LOAD_OUT_OF_DATE_DESC =                "Это может привести к ошибкам из-за несовместимых аддонов."
L.REMEMBER_UNINSTALLED_ADDONS =          "Запоминать удаленные аддоны"
L.REMEMBER_UNINSTALLED_ADDONS_DESC =     "Сохранять удаленные аддоны в профилях и помнить, были ли они включены."
L.CHARLIST_REALMS =                      "Игровые миры в списке персонажей"
L.CHARLIST_REALMS_DESC =                 "Группировать персонажей по игровым мирам."
L.CHARLIST_RULESETS =                    "Наборы правил списка персонажей"
L.CHARLIST_RULESETS_DESC =               "Классифицировать персонажей по наборам правил."
L.CHARLIST_SORT =                        "Сортировка списка персонажей"
L.CHARLIST_SORT_DESC =                   "Выбрать способ сортировки для списка персонажей."
L.ALPHABETICAL =                         HOUSING_CHEST_SORT_TYPE_ALPHABETICAL -- "Alphabetical"
L.CLASS =                                CLASS -- "Class"

-- Addon List
L.INSTALLED =                            "Установлено"
L.CATEGORIES =                           CATEGORIES -- "Categories"
L.CATEGORIES_WIKI =                      L.CATEGORIES .. " (Вики)"
L.ENABLESTATE =                          "Состояние активности"
L.ENABLED =                              PVP_WAR_MODE_ENABLED -- "Enabled"
L.DISABLED =                             ADDON_DISABLED -- "Disabled"
L.CANCEL =                               CANCEL -- "Cancel"
L.APPLY_CHANGES =                        TRANSMOG_SITUATIONS_APPLY -- "Apply Changes"
L.RELOADUI =                             RELOADUI -- "Reload UI"
L.REAPPLY =                              "Применить (повторно)"
L.ENABLE_ALL =                           ENABLE_ALL_ADDONS -- "Enable All"
L.DISABLE_ALL =                          DISABLE_ALL_ADDONS -- "Disable All"
L.REVERT =                               COOLDOWN_VIEWER_SETTINGS_BUTTON_REVERT_CHANGES -- "Revert"
L.OUT_OF_DATE =                          ADDON_INTERFACE_VERSION -- "Out of date"
L.INCOMPATIBLE =                         ADDON_INCOMPATIBLE -- "Incompatible"
L.REQUIRES_RELOAD =                      REQUIRES_RELOAD -- "Requires Reload"
L.DEPENDENCY_DISABLED =                  ADDON_DEP_DISABLED -- "Dependency disabled"
L.DEPENDENCY_MISSING =                   ADDON_DEP_MISSING -- "Dependency missing"
L.CHANGE_PENDING =                       "Ожидает изменений"
L.DEPENDENCIES =                         ADDON_DEPENDENCIES -- "Dependencies: " (note the included trailing space)
L.UNCATEGORIZED =                        STABLE_PET_UNCATEGORIZED -- "Uncategorized"
L.ALL =                                  ALL -- "All"
L.NOT_APPLICABLE =                       NOT_APPLICABLE -- "N/A"
L.DELETE_CHARACTER =                     "Удалить выбранного персонажа"

-- Profiles
L.PROFILES =                             "Профили"
L.LOGIN_PROFILE =                        "Профиль при входе"
L.LOGIN_PROFILES =                       "Профили при входе"
L.LOGIN_PROFILE_DESC1 =                  "Включает аддоны при входе в игру."
L.LOGIN_PROFILE_DESC2 =                  "Автоматически применяется к персонажам, которые соответствуют условиям загрузки. Применяются все подходящие профили."
L.STANDARD_PROFILE =                     "Стандартный профиль"
L.STANDARD_PROFILES =                    "Стандартные профили"
L.STANDARD_PROFILE_DESC1 =               "Включает аддоны во время игры."
L.STANDARD_PROFILE_DESC2 =               "Применяется вручную к конкретным персонажам. Можно применить только один профиль за раз."

L.SET_LOAD_CONDITIONS =                  "Настройка условий загрузки"
L.ENABLE_ADDONS =                        "Включить аддоны"
L.APPLY_PROFILE =                        "Применить профиль к %s" -- %s becomes a character name
L.ADDONS =                               "Аддоны"
L.SAVE_ADDONS =                          "Сохранить %d аддонов" -- %d becomes a number
L.NEW_PROFILE =                          "Новый профиль"
L.ENABLE_PROFILE =                       "Включить профиль"
L.RENAME_PROFILE =                       "Переименовать профиль"
L.DELETE_PROFILE =                       "Удалить профиль"
L.PROFILE_NAME_NEW =                     "Новое имя профиля:"
L.PROFILE_NAME_EXISTS =                  "Профиль с таким именем уже существует."
L.PROFILE_NOT_FOUND =                    "Профиль не найден."
L.DELETE_NAME_Q =                        "Удалить %s?" -- %s becomes a name
L.RELOAD_AND_ENABLE =                    "Перезагрузить интерфейс и включить %s?" -- %s becomes a name

L.CONDITION = {}
L.CONDITION[1] =                         CHARACTER -- "Character"
L.CONDITION[2] =                         NAME -- "Name"
L.CONDITION[3] =                         LEVEL -- "Level"
L.CONDITION[4] =                         "Игровой мир"
L.CONDITION[5] =                         TRANSMOG_SOURCE_6 -- "Profession"
L.CONDITION[6] =                         CLASS -- "Class"
L.CONDITION[7] =                         "Набор правил"
L.CONDITIONSTATE = {}
L.CONDITIONSTATE[1] =                    "любой"
L.CONDITIONSTATE[2] =                    "все"
L.CONDITIONSTATE[3] =                    "меньше чем"
L.CONDITIONSTATE[4] =                    "равно"
L.CONDITIONSTATE[5] =                    "является одним из"
L.CONDITIONSTATE[6] =                    "больше чем"
L.CONDITIONSTATE[7] =                    "не равно"
L.CONDITIONSTATE[8] =                    "не является ни одним из"
L.CONDITIONSTATE[9] =                    "начинается с"
L.CONDITIONSTATE[10] =                   "заканчивается на"
L.CONDITIONSTATE[11] =                   "содержит"
L.CONDITIONSTATE[12] =                   "не содержит"
L.RULESET = {}
L.RULESET[1] =                           GDAPI_REALMTYPE_NORMAL -- "Normal"
L.RULESET[2] =                           GDAPI_REALMTYPE_PVP -- "PvP"
L.RULESET[3] =                           "Ролевой"
L.RULESET[4] =                           "Ролевой PvP"
L.RULESET[5] =                           GUILD_PLAYSTYLE_HARDCORE -- "Hardcore"

L.LOADCONDITION_WARNING1 =               "ВНИМАНИЕ:" -- Uppercase
L.LOADCONDITION_WARNING2 =               "Аддоны, не входящие ни в один из подходящих профилей при входе, будут отключены при входе в игру."
L.LOADCONDITION_MATCH1 =                 "Соответствие" -- followed by an any/all dropdown
L.LOADCONDITION_MATCH2 =                 "из этих условий для профиля %s:" -- preceded by an any/all dropdown, %s becomes a profile name
L.LOADCONDITION_VALID =                  "Условие загрузки корректно."
L.LOADCONDITION_INCOMPLETE =             "Условие загрузки заполнено не полностью."

L.LOADCONDITION_NEWCHAR1 =               "%s видит этого персонажа впервые (какая жалость)." -- You can omit the (so sad) joke if it doesn't work in your language, %s becomes the addon name
L.LOADCONDITION_NEWCHAR2 =               "Перезагрузить интерфейс, чтобы применить профили при входе?"
