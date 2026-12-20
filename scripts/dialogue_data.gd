class_name DialogueData
extends RefCounted

const FLOOR_NAMES: Array[String] = ["", "순례자의 회랑", "기도의 제단", "포식의 전당", "살의 벽", "주신의 식탁"]


func floor_intro(floor_index: int) -> Array[Dictionary]:
	match floor_index:
		1:
			return [
				{"speaker": "narration", "text": "1층 · " + FLOOR_NAMES[1]},
				{"speaker": "narration", "text": "축축한 돌계단마다 쇠비린내가 스며 있다."},
				{"speaker": "pet", "text": "냄새가 좋지, 필멸자? 먼저 오른 놈들 피다."},
				{"speaker": "hero", "text": "네가 여기 지나갔을 거야. 반드시 찾을게."},
			]
		2:
			return [
				{"speaker": "narration", "text": "2층 · " + FLOOR_NAMES[2]},
				{"speaker": "narration", "text": "부서진 제단 위로 찬송가 대신 신음이 흐른다."},
				{"speaker": "pet", "text": "기도하면 구원받는다 믿었지. 참 가여워."},
				{"speaker": "hero", "text": "거짓된 기도 따위, 내가 전부 부숴 주마."},
			]
		3:
			return [
				{"speaker": "narration", "text": "3층 · " + FLOOR_NAMES[3]},
				{"speaker": "narration", "text": "황금빛 샹들리에 아래 찢긴 영혼들이 떠돈다."},
				{"speaker": "pet", "text": "보여? 신들은 여기서 제물을 음미하지."},
				{"speaker": "hero", "text": "승천이 아니었어. 전부 먹어 치우고 있었군."},
			]
		4:
			return [
				{"speaker": "narration", "text": "4층 · " + FLOOR_NAMES[4]},
				{"speaker": "narration", "text": "벽면이 숨 쉬듯 꿈틀대며 낯익은 울음을 낸다."},
				{"speaker": "pet", "text": "네 친구의 살점도 저 어딘가 붙어 있겠지."},
				{"speaker": "hero", "text": "닥쳐. 아직 늦지 않았어. 조금만 기다려."},
			]
		5:
			return [
				{"speaker": "narration", "text": "5층 · " + FLOOR_NAMES[5]},
				{"speaker": "boss", "text": "천한 필멸자가 감히 신의 만찬에 기어올랐구나."},
				{"speaker": "pet", "text": "드디어 왔군. 저 썩은 신의 목을 따자."},
				{"speaker": "hero", "text": "내 친구를 돌려놔. 오늘 네 식탁을 뒤엎겠다."},
			]
		_:
			return []


func room_clear_line(floor_index: int, rng: RandomNumberGenerator) -> Dictionary:
	var pool: Array[Dictionary] = []
	match floor_index:
		1:
			pool = [
				{"speaker": "pet", "text": "겨우 이 정도로 숨이 차나, 필멸자?"},
				{"speaker": "hero", "text": "아직 멀었어. 더 위로 올라가야 해."},
				{"speaker": "pet", "text": "피 맛이 나쁘지 않군. 더 베어라."},
				{"speaker": "hero", "text": "네 흔적이 아직 남아 있어. 멈출 수 없어."},
			]
		2:
			pool = [
				{"speaker": "pet", "text": "신의 종들도 썰리니 별것 없지?"},
				{"speaker": "hero", "text": "기도로 가린 비명, 이제 내가 끝낸다."},
				{"speaker": "pet", "text": "성가가 멎었군. 아주 듣기 좋아."},
				{"speaker": "hero", "text": "제단 뒤에 숨은 진실을 확인해야 해."},
			]
		3:
			pool = [
				{"speaker": "pet", "text": "잘 싸우는군, 필멸자. 내 살점이 아깝지 않아."},
				{"speaker": "hero", "text": "이 지옥을 만든 놈들을 용서 못 해."},
				{"speaker": "pet", "text": "영혼을 뜯어먹던 괴물들이다. 전부 쓸어버려."},
				{"speaker": "hero", "text": "조금만 더 가면 네 목소리가 닿을까."},
			]
		4:
			pool = [
				{"speaker": "pet", "text": "벽이 울부짖는군. 곧 정상이야, 필멸자."},
				{"speaker": "hero", "text": "숨이 막혀도 걸어. 네가 위에서 기다려."},
				{"speaker": "pet", "text": "인간답게 굴 시간은 얼마 안 남았다."},
				{"speaker": "hero", "text": "몸이 어떻든 상관없어. 끝까지 간다."},
			]
		5:
			pool = [
				{"speaker": "pet", "text": "문 너머에 주신이 있다. 각오해라, 필멸자."},
				{"speaker": "hero", "text": "이 문만 열면 끝이야. 반드시 데려갈게."},
				{"speaker": "pet", "text": "수천 년 묵은 원한을 갚을 차례다."},
				{"speaker": "hero", "text": "두렵지 않아. 친구와의 약속을 지킨다."},
			]
		_:
			return {}
	return pool[rng.randi_range(0, pool.size() - 1)]


func death_lines(part: String) -> Array[Dictionary]:
	match part:
		"left_arm":
			return [
				{"speaker": "pet", "text": "또 죽었군, 필멸자. 일어나려면 대가를 치러."},
				{"speaker": "pet", "text": "네 왼팔은 내가 가져간다. 내 살점으로 채워주지."},
			]
		"right_arm":
			return [
				{"speaker": "pet", "text": "그리 쉽게 쓰러져서야 신을 베겠나, 필멸자?"},
				{"speaker": "pet", "text": "오른팔을 내놓아라. 대신 더 날카로운 발톱을 주마."},
			]
		"legs":
			return [
				{"speaker": "pet", "text": "다리가 꺾였군. 기어서라도 오를 텐가, 필멸자?"},
				{"speaker": "pet", "text": "네 두 다리는 내 것이다. 짐승의 발로 다시 뛰어라."},
			]
		"eyes":
			return [
				{"speaker": "pet", "text": "어둠 속에서 눈을 감았군, 필멸자. 깨어나라."},
				{"speaker": "pet", "text": "네 눈은 내가 삼킨다. 이제 원한의 시야로 보게 될 거다."},
			]
		_:
			return []


func boss_intro() -> Array[Dictionary]:
	return [
		{"speaker": "boss", "text": "어서 오너라, 필멸자. 네 친구는 참 달콤한 영혼이었다."},
		{"speaker": "hero", "text": "네가 먹어 치운 건가. 승천은 전부 거짓이었어."},
		{"speaker": "boss", "text": "거짓이라니. 신이 가축을 기르고 먹는 것은 당연한 섭리다."},
		{"speaker": "boss", "text": "인간의 기도와 살점은 모두 나의 영원을 위한 양식일 뿐."},
		{"speaker": "hero", "text": "그 역겨운 섭리, 내 손으로 끝내 주겠다."},
	]


func floor_choice(floor_index: int) -> Dictionary:
	match floor_index:
		1:
			var lines: Array[Dictionary] = [
				{"speaker": "narration", "text": "어둠 속에서 외신이 꿈틀대는 검은 살점을 내민다."},
				{"speaker": "pet", "text": "삼켜라, 필멸자. 약한 몸으로는 이 층도 못 넘는다."},
			]
			return {
				"lines": lines,
				"options": [
					{"text": "살점을 삼켜 힘을 얻는다", "effect": "power"},
					{"text": "거절하고 인간의 몸을 지킨다", "effect": "mercy"},
				],
			}
		2:
			var lines: Array[Dictionary] = [
				{"speaker": "narration", "text": "피 묻은 제단 위에 찢긴 기도문이 놓여 있다."},
				{"speaker": "pet", "text": "태워 버려라. 저주의 재가 네 칼날을 날카롭게 할 테니."},
				{"speaker": "hero", "text": "누군가 마지막까지 매달렸던 흔적이야."},
			]
			return {
				"lines": lines,
				"options": [
					{"text": "기도문을 불태워 원한을 흡수한다", "effect": "power"},
					{"text": "기도문을 접어 고요히 묵념한다", "effect": "mercy"},
				],
			}
		3:
			var lines: Array[Dictionary] = [
				{"speaker": "narration", "text": "바닥에 반쯤 뜯긴 희미한 영혼이 떨고 있다."},
				{"speaker": "pet", "text": "어차피 꺼질 불씨다. 내가 먹어 치우게 내버려 둬."},
			]
			return {
				"lines": lines,
				"options": [
					{"text": "외신에게 영혼을 넘겨 힘을 키운다", "effect": "power"},
					{"text": "영혼을 감싸 안아 편히 보내 준다", "effect": "mercy"},
				],
			}
		4:
			var lines: Array[Dictionary] = [
				{"speaker": "narration", "text": "살벽 틈새에 친구가 차고 있던 부러진 성물이 박혀 있다."},
				{"speaker": "soul", "text": "미안해… 이제는 돌아갈 수 없을 것 같아."},
				{"speaker": "pet", "text": "부숴서 힘으로 바꿔라, 필멸자. 감상은 죽음을 부른다."},
			]
			return {
				"lines": lines,
				"options": [
					{"text": "성물을 부숴 외신의 힘으로 삼는다", "effect": "power"},
					{"text": "부러진 성물을 품에 고이 간직한다", "effect": "mercy"},
				],
			}
		_:
			return {}
