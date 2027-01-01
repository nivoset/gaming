extends RefCounted

# Points are in member order. Leave the middle of a meeting open for the player.
static func build(m, groups) -> void:
	match m.job:
		m.Job.GALLERY:
			groups.add(m, ["Exhibition secretary", "Case fitter", "Catalogue editor"],
				["Which of the cases still needs a label?", "The one by the south doors.", "I’ll check the numbers once more."],
				[Vector3(-3, 0, 6.4), Vector3(-1.8, 0, 8), Vector3(-0.7, 0, 6.4)],
				[Vector3(-7, 0, 12), Vector3(-2, 0, 14), Vector3(3.5, 0, 12)],
				["#7b5464", "#6f7963", "#bf8951"])
		m.Job.CONSERVATORY:
			groups.add(m, ["Society chair", "Nurseryman", "Show steward"],
				["We’ll bring them through in sixes.", "Keep them well back from the orchid.", "I’ll fetch the next party."],
				[Vector3(-1.1, 0, 7), Vector3(0, 0, 8.7), Vector3(1.1, 0, 7)],
				[Vector3(-2.35, 0, 10.85), Vector3(0, 0, 14.9), Vector3(3.1, 0, 12.7)],
				["#896376", "#6b7550", "#ba8240"])
			groups.add(m, ["Rose judge", "Rose grower"],
				["They gave the red one first prize.", "In this light I’d have picked the cream."],
				[Vector3(-1.3, 0, 29.7), Vector3(0.65, 0, 29.6)],
				[Vector3(-4.2, 0, 27.8), Vector3(3.9, 0, 27.6)],
				["#4f7b72", "#936449"])
		m.Job.MAPLEWOOD:
			if m.maplewood.after_dark:
				groups.add(m, ["Market cashier", "Closing clerk", "Shop assistant"],
					["Has the last bus gone?", "We’d have heard it turn the corner.", "Let’s wait under the light."],
					[Vector3(-41, 0, -5.95), Vector3(-39.9, 0, -7.55), Vector3(-38.8, 0, -5.95)],
					[Vector3(-42, 0, -10), Vector3(-39.8, 0, -10.7), Vector3(-36, 0, -9.5)],
					["#78554c", "#596c7e", "#b58d54"])
			else:
				groups.add(m, ["Harold’s sister", "Next-door neighbor", "Neighbor with the paper"],
					["Is he still trying to get it started?", "Been at it since breakfast.", "He’ll be wanting a push in a minute."],
					[Vector3(6.7, 0, -7.25), Vector3(7.7, 0, -8.07), Vector3(8.9, 0, -7.25)],
					[Vector3(6.25, 0, -8.9), Vector3(7.05, 0, -11.1), Vector3(9.2, 0, -9.3)],
					["#97654f", "#4f7381", "#958448"])
		m.Job.COLLEGE:
			if m.college.scenario == m.College.PRANK:
				groups.add(m, ["Drama tutor", "Student reader", "Rehearsal assistant"],
					["Take it again from the entrance.", "Shall I wait for the applause?", "Watch for my hand from the wing."],
					[Vector3(28, 0.43, -1.2), Vector3(29.1, 0.43, -2.85), Vector3(30.2, 0.43, -1.2)],
					[Vector3(27.4, 0.43, -3.65), Vector3(29, 0.43, -4.95), Vector3(30.6, 0.43, -3.6)],
					["#7c5166", "#637776", "#b78946"])
			else:
				groups.add(m, ["Department secretary", "Teaching fellow", "Office junior"],
					["Is that the last of the finals?", "History goes to the print room first.", "Records will keep a copy upstairs."],
					[Vector3(-2, 0.02, -26.6), Vector3(-0.8, 0.02, -25.05), Vector3(0.4, 0.02, -26.6)],
					[Vector3(-2.9, 0.02, -21.6), Vector3(-0.7, 0.02, -20), Vector3(1, 0.02, -22.6)],
					["#815367", "#617660", "#a96e47"])
			groups.add(m, ["Choir alto", "Choir tenor", "Accompanist", "Choir bass"],
				["Did anybody bring the key?", "I left it with the usher.", "We’ll need a piano.", "Come on, we’ll ask inside."],
				[Vector3(4.1, 0, 9.6), Vector3(6.05, 0, 9.35), Vector3(3.95, 0, 11.2), Vector3(6.2, 0, 11.35)],
				[Vector3(1.2, 0, 8.7), Vector3(10.4, 0, 8.9), Vector3(1.45, 0, 12.2), Vector3(8.5, 0, 11.65)],
				["#807050", "#605579", "#9c5459", "#406d76"])
		m.Job.MUSEUM:
			groups.add(m, ["Loan secretary", "Packing foreman", "Catalogue typist"],
				["Have we a receipt for each case?", "One for each. Two for the loan.", "Leave the carbon copies with me."],
				[Vector3(18.15, 0, 7.9), Vector3(19.4, 0, 6.2), Vector3(20.55, 0, 7.9)],
				[Vector3(16.9, 0, 3.4), Vector3(19.4, 0, 3.1), Vector3(21.6, 0, 3.6)],
				["#835268", "#7a7758", "#508185"])
			groups.add(m, ["Art club president", "Visiting painter", "Art club member"],
				["We’ve time for one more room.", "I’d like to see the loan pictures.", "They’re through the west doors."],
				[Vector3(21.5, 0, 37.7), Vector3(22.6, 0, 36.1), Vector3(23.7, 0, 37.7)],
				[Vector3(19.45, 0, 33.3), Vector3(22.1, 0, 33.1), Vector3(24.8, 0, 33.1)],
				["#65774f", "#85534a", "#876689"])
