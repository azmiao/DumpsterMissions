# 原版任务 ID（Steam 构建 27058657）

从本地游戏的 `DT_LocalizationTaskText`、剧情、劫案、教程和挑战数据表交叉核对。下表 ID 可复制到 [config.lua](Mods/DumpsterMissions/scripts/config.lua) 的 `RequiredByTask`；不要加 `task.` 前缀或 `.text` 后缀。

## 建议先试的计数任务

| TaskTextID | 目标 | 原版三人表数量 |
| --- | --- | ---: |
| `house_1_trashcan` | 打翻垃圾桶 | 6 |
| `farm_1_egg` | 打碎鸡蛋 | 12 |
| `school_1_homework` | 吃掉学生作业 | 4 |
| `office_1_donut` | 吃甜甜圈 | 15 |
| `office_1_coffeemug` | 打碎咖啡杯 | 15 |
| `house_3_breakanumberofwindows` | 打碎窗户 | 8 |
| `heist_school_balloons` | 戳破气球 | 18 |

例如 `["house_3_breakanumberofwindows"] = { [6] = 9, [12] = 10 }` 表示 6–11 人打碎 9 扇窗户、12 人起打碎 10 扇。**配置不会增加场景里的目标物**；加量前先确认关卡有足够数量。

表中数字是原版资产的 `Required`，不代表 4 人以上实机最终取值。`—` 表示该表未找到该 ID；`?` 表示确认 ID、未确认原始数量。4 人以上开局以 `LogTaskRequirements = true` 打出的 `TASK_INFO` 为准。

## 剧情任务

| TaskTextID | 游戏英文目标 | 1 / 2 / 3 人 |
| --- | --- | --- |
| `farm_1_bigpumpkin` | Steal the prized pumpkin | — / 1 / 1 |
| `farm_1_chicken` | Kidnap chickens | 5 / 6 / 8 |
| `farm_1_egg` | Break some eggs | 8 / 10 / 12 |
| `farm_1_farmerbed` | Dump milk on the farmer's bed | 1 / 1 / 1 |
| `farm_1_milksource` | Fill a bucket with milk | 1 / 1 / 1 |
| `farm_2_basementdoor` | Break into the basement | 1 / 1 / 1 |
| `farm_2_beansfood` | Eat cans of beans | 3 / 4 / 7 |
| `farm_2_dog` | Befriend a guard dog | 3 / 3 / 5 |
| `farm_2_okroasted` | Eat roasted marshmallows on a stick | 1 / 2 / 3 |
| `farm_2_propane` | Make a big explosion | ? / 1 / 1 |
| `hideout_1_boot` | Steal one of the Exterminator's spare boots | 1 / 1 / — |
| `hideout_1_boots` | Steal the Exterminator's spare boots | — / — / 2 |
| `hideout_1_cagedraccoon` | Free the caged raccoons | ? / 8 / 8 |
| `hideout_1_johnshome` | Wreck the Exterminator's apartment | ? / 40 / 50 |
| `hideout_1_money` | Eat the Exterminator's life savings | 4 / 4 / 4 |
| `hideout_1_mousetrap` | Hurt the Exterminator with his own mousetraps | — / 3 / 7 |
| `hideout_1_vantire` | Steal wheels from the Exterminator's van | — / — / 2 |
| `hideout_1_vantire_single` | Steal a wheel from the Exterminator's van | — / 1 / — |
| `hideout_2_bigteddy` | Steal the Exterminator's greatest treasure | 1 / 1 / 1 |
| `hideout_2_vault` | Break into the vault | 1 / 1 / 1 |
| `hideout2_defeatjohn` | Defeat John Exterminator | 100 / 100 / 100 |
| `house_1_coffee` | Brew and drink a pot of coffee | 3 / 3 / 3 |
| `house_1_garden` | Wreck the garden | 10 / 10 / 13 |
| `house_1_lawnmower` | Steal a lawn mower | — / 1 / 1 |
| `house_1_playedbasketball` | Play some basketball | 3 / 6 / 8 |
| `house_1_toilet_1p` | Clog a toilet | 1 / — / — |
| `house_1_toilet_23p` | Clog toilets | — / 2 / 2 |
| `house_1_trashcan` | Knock over trash cans | 4 / 4 / 6 |
| `house_2_airhorn_12p` | Steal an airhorn | 1 / 1 / — |
| `house_2_airhorn_3p` | Steal airhorns | — / — / 2 |
| `house_2_gamercomputer` | Steal a gamer computer | — / — / 1 |
| `house_2_gnome` | Seek and destroy garden gnomes | 8 / 10 / 10 |
| `house_2_goldingot_1p` | Steal a gold bar from a safe | 1 / — / — |
| `house_2_goldingot_23p` | Steal gold bars from a safe | — / 2 / 3 |
| `house_2_trumpet` | Steal a trumpet | 1 / 1 / 1 |
| `house_2_tv` | Steal TVs | — / 2 / 2 |
| `house_3_breakanumberofwindows` | Break the windows | 8 / 8 / 8 |
| `house_3_goldingot` | Steal gold bars from safes | 2 / 4 / 4 |
| `house_3_motionsensor` | Destroy motion sensors | — / 6 / 5 |
| `house_3_roomba` | Flip over robot vacuums | 8 / 12 / 10 |
| `house_3_scoredagoal` | Score a soccer goal | 1 / — / — |
| `house_3_toiletpaper` | Steal toilet paper | 3 / 3 / 3 |
| `house_3_tv` | Steal wall-mounted TVs | — / 2 / 3 |
| `office_1_bigportrait` | Steal the manager's big portrait | — / 1 / 1 |
| `office_1_coffeemug` | Break coffee mugs | 6 / 8 / 15 |
| `office_1_donut` | Eat donuts | 6 / 8 / 15 |
| `office_1_manager` | Destroy the manager's office | 40 / 45 / 50 |
| `office_1_roomba_1p` | Kidnap a robot vacuum | 3 / — / — |
| `office_1_roomba_23p` | Kidnap robot vacuums | — / 5 / 7 |
| `office_1_vendingmachine_1p` | Eat a snack from vending machines | 1 / — / — |
| `office_1_vendingmachine_23p` | Eat snacks from vending machines | — / 2 / 6 |
| `office_2_2ndflooroffice2` | Break into the 2nd floor | 1 / 1 / 1 |
| `office_2_electricpanel` | Destroy electrical panels | 3 / 4 / 5 |
| `office_2_makeamess` | Wreck the office | 150 / 300 / 500 |
| `office_2_securityservers` | Dump water on the computer servers | 10 / 12 / 30 |
| `school_1_cookedpizza` | Cook and eat some pizza | 3 / 4 / 6 |
| `school_1_dodgeball` | Play dodgeball with the Exterminator | 4 / 7 / 10 |
| `school_1_frog` | Put frogs in the bathrooms | 3 / 4 / 6 |
| `school_1_homework` | Eat students' homework | 4 / 3 / 4 |
| `school_1_schooltrophy_2p` | Steal big school trophies | — / 2 / — |
| `school_1_schooltrophy_3p` | Steal all the big school trophies | — / — / 3 |
| `school_2_fireswitch` | Set off the fire sprinklers | 4 / 4 / 4 |
| `school_2_musicinstrument` | Steal musical instruments | ? / 3 / 5 |
| `school_2_principalsoffice` | Spray paint the principal's office | — / 30 / 40 |
| `school_2_skeleton` | Steal the lab skeleton | — / 1 / 1 |
| `school_2_snowball` | Have a snowball fight with the Exterminator | ? / 5 / 5 |
| `school_2_volcano` | Perform a volcano science experiment | ? / ? / ? |

## 劫案任务

| TaskTextID | 游戏英文目标 | 1 / 2 / 3 人 / Staging |
| --- | --- | --- |
| `heist_farm_egg` | Egg the houses | — / — / ? / ? |
| `heist_farm_explosions` | Cause some explosions | — / 2 / 4 / 3 |
| `heist_farm_juice` | Make fresh apple cider | 1 / 1 / 1 / 1 |
| `heist_farm_leafpiles` | Ruin leaf piles | 4 / 4 / 5 / 4 |
| `heist_farm_pumpkins` | Smash pumpkins | 5 / 5 / 7 / 7 |
| `heist_farm_roosters` | Beat up some roosters | 4 / 6 / 8 / 6 |
| `heist_hideout_defeatjoe` | Defeat Joe Exterminator | ? / ? / ? / ? |
| `heist_hideout_defeatjohn` | Defeat John Exterminator | ? / ? / ? / ? |
| `heist_hideout_jimothy` | Rescue Jimothy | ? / ? / ? / ? |
| `heist_house_candycanes` | Find and eat candy canes | 5 / 5 / 6 / 6 |
| `heist_house_chestnuts` | Roast chestnuts on the fire and eat them | — / — / ? / ? |
| `heist_house_presents` | Open presents early | 5 / 5 / 7 / 7 |
| `heist_house_santahat` | Steal Santa's hat | 1 / 1 / 1 / 1 |
| `heist_house_tree` | Steal the Christmas tree | — / ? / ? / ? |
| `heist_house_turkey` | Bake and eat the turkey | 1 / 1 / 1 / 1 |
| `heist_office_cameras` | Destroy security cameras | 3 / 4 / 5 / 5 |
| `heist_office_documents` | Find and eat the Exterminator's drawings | ? / ? / ? / ? |
| `heist_office_monitors` | Smash the strange monitors | 5 / 5 / 5 / 5 |
| `heist_office_printers` | Sabotage printers | 2 / 2 / 3 / 3 |
| `heist_office_roombas` | Short-circuit robot vacuums with water | — / 2 / 3 / 3 |
| `heist_office_watercoolers` | Steal water coolers | — / 2 / 4 / 4 |
| `heist_school_balloons` | Pop a bunch of balloons | 18 / 18 / 18 / 18 |
| `heist_school_discoball` | Steal the disco ball | — / 1 / 1 / 1 |
| `heist_school_dj` | Blast some party music! | 1 / 1 / 1 / 1 |
| `heist_school_frogs` | Adopt the escaped frogs | 2 / 4 / 6 / 6 |
| `heist_school_punch` | Add toilet water to the punch bowl | 1 / 1 / 1 / 1 |
| `heist_school_spray` | Use condiments to repaint the gym | 20 / 30 / 50 / 50 |

## 教程任务

| TaskTextID | 游戏英文目标 | 教程表数量 |
| --- | --- | --- |
| `tutorial_1_sandwich` | Eat sandwiches | 3 |
| `tutorial_1_scarecrow` | Bark at a scarecrow | 1 |
| `tutorial_1_stealnumberofitems` | Bring something back to the burrow | 1 |
| `tutorial_1_wearanumberofitems` | Wear a silly hat | 1 |
| `tutorial_1_woodentarget` | Hit wooden targets | 3 |

## 挑战

挑战表有该 ID ≠ 当前对局的任务列表一定会加载它。限时、特殊条件和写死数量的挑战不建议拿来加量。

| TaskTextID | 游戏英文目标 | 挑战表数量 |
| --- | --- | --- |
| `farm_1_horseshoe` | Play a game of horseshoes | 4 |
| `farm1_challenge1` | Beat within 12 minutes | ? |
| `farm1_challenge3` | Break 4 of the Exterminator's traps | 4 |
| `farm2_challenge1` | Beat within 15 minutes | ? |
| `farm2_challenge2` | Put all frogs and chickens in the basement | 8 |
| `farm2_challenge3` | Make the Exterminator slip and fall | 1 |
| `hideout1_challenge1` | Beat within 20 minutes | ? |
| `hideout1_challenge2` | Talk to the creature in the walls | 1 |
| `hideout1_challenge3` | Don't enter the laundromat | 1 |
| `hideout2_challenge1` | Beat within 10 minutes | ? |
| `hideout2_challenge2` | Hurt John in 6 unique ways | 6 |
| `hideout2_challenge3` | Steal the treasure while John is conscious | 1 |
| `house1_challenge1` | Beat within 9 minutes | ? |
| `house1_challenge2` | Set off a loud alarm | 1 |
| `house1_challenge3` | GOOOOAAALLL!!! | 1 |
| `house2_challenge1` | Beat within 15 minutes | ? |
| `house2_challenge2` | Extract 5 gnomes from the area | 5 |
| `house2_challenge3` | Make and drink coffee (again) | 3 |
| `office1_challenge1` | Beat within 14 minutes | ? |
| `office1_challenge2` | Find and steal the hiding gnome | 1 |
| `office1_challenge3` | Drop the chandelier on the Exterminator | 1 |
| `office2_challenge1` | Beat within 16 minutes | ? |
| `office2_challenge2` | Destroy every single motion sensor | 10 |
| `office2_challenge3` | Electrocute 3 robots | 3 |
| `school1_challenge1` | Beat within 15 minutes | ? |
| `school1_challenge2` | Find and eat 6 pieces of chewed gum | 6 |
| `school1_challenge3` | Have a food fight with the Exterminator | 10 |
| `school2_challenge1` | Beat within 20 minutes | ? |
| `school2_challenge2` | Put snow on the principal's desk | 1 |
| `school2_challenge3` | Beat with no raccoons jailed | ? |

## 仅在任务文本表中确认

这几项未在上述关卡或挑战表匹配到，不建议直接配置。随机任务表也没有匹配到这套静态任务 ID；随机局用 `TASK_INFO` 核对，不要把目标英文名或物品标签当成 ID。

- `ga_knockover_1` — Knock over items
- `heist_farm_clocks` — Steal the clocks
- `school_2_intercom` — Make an announcement over the intercom
