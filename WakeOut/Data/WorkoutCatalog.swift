import Foundation

enum WorkoutCatalog {
    // MARK: - Arm Exercises (สร้างกล้ามแขน)

    static let pushUp = Exercise(
        id: "push_up",
        thaiName: "วิดพื้นมาตรฐาน",
        englishName: "Standard Push-Up",
        shortTagline: "ท่าพื้นฐานปั้นหลังแขนและอกให้แน่น",
        category: .arms,
        difficulty: .beginner,
        equipment: .bodyweight,
        primaryMuscles: [.triceps, .chest],
        secondaryMuscles: [.shoulders, .upperAbs],
        animationKind: .pushUp,
        defaultTarget: .reps(count: 10),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจเข้า • ค่อยๆ ลดตัวลง",
            secondHalfPhase: "หายใจออก • ดันตัวขึ้น",
            breathingCue: "หายใจเข้าตอนลดตัวลง • หายใจออกตอนดันขึ้น",
            demoSummaryThai: "หายใจเข้า ลดตัวลง → หายใจออก ดันตัวขึ้น นับหนึ่ง"
        ),
        stepsThai: [
            "วางมือบนพื้นกว้างกว่าไหล่เล็กน้อย เหยียดลำตัวตรงเป็นเส้นเดียว",
            "งอศอกเฉียงออกประมาณ 45 องศา ค่อยๆ ลดหน้าอกลงใกล้พื้น",
            "ออกแรงดันฝ่ามือขึ้นจนแขนเกือบตึง เกร็งหน้าท้องตลอดเวลา"
        ],
        proTipThai: "ถ้ายังหนักไป สามารถวางเข่าแตะพื้น (Knee Push-Up) ได้ กล้ามแขนได้แรงเหมือนกันและเซฟหลังกว่า!",
        avoidMistakeThai: "อย่าปล่อยสะโพกแอ่นตกพื้น หรือกางศอกออก 90 องศาเพราะจะเจ็บหัวไหล่",
        caloriesEstimate: 10
    )

    static let diamondPushUp = Exercise(
        id: "diamond_push_up",
        thaiName: "วิดพื้นมือชิดเพชร",
        englishName: "Diamond Push-Up",
        shortTagline: "โฟกัสหลังแขนเต็มๆ ให้แขนดูใหญ่และกระชับ",
        category: .arms,
        difficulty: .intermediate,
        equipment: .bodyweight,
        primaryMuscles: [.triceps],
        secondaryMuscles: [.chest, .shoulders],
        animationKind: .diamondPushUp,
        defaultTarget: .reps(count: 8),
        recommendedSets: 3,
        restSeconds: 25,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจเข้า • ลดอกลงหามือ",
            secondHalfPhase: "หายใจออก • ดันขึ้นเกร็งหลังแขน",
            breathingCue: "หายใจเข้าตอนลดอกลง • หายใจออกตอนดันขึ้น",
            demoSummaryThai: "หายใจเข้า ลดอกลงหามือ → หายใจออก ดันขึ้นเกร็งหลังแขน นับหนึ่ง"
        ),
        stepsThai: [
            "วางมือชิดกันใต้กลางหน้าอก ให้นิ้วโป้งและนิ้วชี้ประกบเป็นรูปสามเหลี่ยมเพชร",
            "หนีบศอกไว้ใกล้ลำตัว ค่อยๆ ลดหน้าอกลงหามือ",
            "ดันตัวขึ้นช้าๆ โฟกัสความตึงที่กล้ามเนื้อหลังแขน"
        ],
        proTipThai: "วางเข่าแตะพื้นช่วงแรกเพื่อคุมท่าให้นิ่ง จะโดนหลังแขนชัดเจนกว่าการฝืนแล้วตัวเอียง",
        avoidMistakeThai: "อย่าดันหน้าไปข้างหน้าเกินมือ ให้หน้าอกอยู่ตรงกับรูปเพชรเสมอ",
        caloriesEstimate: 12
    )

    static let chairDip = Exercise(
        id: "chair_dip",
        thaiName: "ดิปหลังแขนกับเก้าอี้",
        englishName: "Chair Tricep Dips",
        shortTagline: "ลดท้องแขนย้อย สร้างกล้ามหลังแขนแบบไม่ต้องใช้อุปกรณ์แพง",
        category: .arms,
        difficulty: .beginner,
        equipment: .chair,
        primaryMuscles: [.triceps],
        secondaryMuscles: [.shoulders],
        animationKind: .chairDip,
        defaultTarget: .reps(count: 12),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจเข้า • หย่อนสะโพกลง",
            secondHalfPhase: "หายใจออก • ดันตัวขึ้น",
            breathingCue: "หายใจเข้าตอนหย่อนสะโพก • หายใจออกตอนดันขึ้น",
            demoSummaryThai: "หายใจเข้า หย่อนสะโพกลง → หายใจออก ดันตัวขึ้น นับหนึ่ง"
        ),
        stepsThai: [
            "หันหลังให้เก้าอี้ที่มั่นคง วางฝ่ามือจับขอบเก้าอี้กว้างเท่าไหล่",
            "ขยับสะโพกออกจากขอบเก้าอี้ งอเข่าเล็กน้อย (หรือเหยียดขาตรงหากอยากเพิ่มความยาก)",
            "งอศอกไปด้านหลังจนแขนตั้งฉาก 90 องศา แล้วดันตัวขึ้นด้วยแรงหลังแขน"
        ],
        proTipThai: "เก็บหลังให้ใกล้ขอบเก้าอี้ไว้ตลอดเวลา ยิ่งเหยียดขาไกลตัวยิ่งหนักขึ้น",
        avoidMistakeThai: "อย่าห่อไหล่ขึ้นไปหาหู และอย่าหย่อนตัวต่ำเกินจนรู้สึกตึงเจ็บหน้าไหล่",
        caloriesEstimate: 10
    )

    static let bicepCurl = Exercise(
        id: "bicep_curl",
        thaiName: "เคิร์ลหน้าแขน (ดัมเบล/ขวดน้ำ)",
        englishName: "Bicep Curl",
        shortTagline: "ท่าหลักสร้างกล้ามหน้าแขนลูกใหญ่แบบชัดเจน",
        category: .arms,
        difficulty: .beginner,
        equipment: .dumbbell,
        primaryMuscles: [.biceps],
        secondaryMuscles: [.forearms],
        animationKind: .bicepCurl,
        defaultTarget: .reps(count: 12),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจออก • พับแขนยกขึ้นบีบหน้าแขน",
            secondHalfPhase: "หายใจเข้า • ค่อยๆ ปล่อยลง",
            breathingCue: "หายใจออกตอนพับแขนขึ้น • หายใจเข้าตอนค่อยๆ ปล่อยลง",
            demoSummaryThai: "หายใจออก พับแขนยกขึ้น → หายใจเข้า ค่อยๆ ปล่อยลง นับหนึ่ง"
        ),
        stepsThai: [
            "ยืนตรงถือดัมเบลหรือขวดน้ำ 1.5 ลิตร หงายฝ่ามือออกด้านหน้า แนบศอกชิดลำตัว",
            "ออกแรงพับแขนยกขึ้นเข้าหาหัวไหล่ พร้อมเกร็งหน้าแขนค้างไว้ 1 วินาที",
            "ค่อยๆ ลดแขนลงช้าๆ นับ 1-2-3 อย่าปล่อยตกตามแรงโน้มถ่วง"
        ],
        proTipThai: "จังหวะค่อยๆ ปล่อยลงช้าๆ คือช่วงที่สร้างกล้ามเนื้อได้ดีที่สุด ล็อกข้อศอกให้อยู่กับที่!",
        avoidMistakeThai: "อย่าโยกหลังหรือเหวี่ยงตัวช่วยยก ถ้ายกไม่ไหวให้ลดน้ำหนักลง",
        caloriesEstimate: 9
    )

    static let hammerCurl = Exercise(
        id: "hammer_curl",
        thaiName: "แฮมเมอร์เคิร์ลปั้นแขนหนา",
        englishName: "Hammer Curl",
        shortTagline: "เสริมทั้งหน้าแขนและท่อนแขนให้ดูเต็มมีมิติ",
        category: .arms,
        difficulty: .beginner,
        equipment: .dumbbell,
        primaryMuscles: [.biceps, .forearms],
        secondaryMuscles: [.shoulders],
        animationKind: .hammerCurl,
        defaultTarget: .reps(count: 12),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจออก • ยกแขนซ้ายขึ้นนิ่งๆ",
            secondHalfPhase: "หายใจเข้า-ออก • สลับยกแขนขวาขึ้น",
            breathingCue: "หายใจออกตอนยกแขนขึ้น • หายใจเข้าตอนลดแขนลง",
            demoSummaryThai: "หายใจออก ยกแขนขึ้นนิ่งๆ → หายใจเข้า ลดแขนสลับข้าง นับหนึ่ง"
        ),
        stepsThai: [
            "ยืนตรงถือดัมเบลหรือขวดน้ำ โดยหันฝ่ามือเข้าหากัน (เหมือนจับค้อน)",
            "ล็อกข้อศอกไว้ข้างลำตัว ยกแขนขึ้นสลับซ้าย-ขวา หรือพร้อมกันทั้งสองข้าง",
            "เกร็งหน้าแขนและท่อนแขนด้านบน 1 วินาที แล้วค่อยๆ ปล่อยลง"
        ],
        proTipThai: "ท่านี้ช่วยสร้างกล้ามเนื้อมัดลึกใต้หน้าแขน (Brachialis) ทำให้แขนดูหนาและมีทรงเร็วขึ้น",
        avoidMistakeThai: "อย่าบิดข้อมือไปมา ให้นิ้วโป้งชี้ขึ้นด้านบนตลอดการเคลื่อนไหว",
        caloriesEstimate: 9
    )

    static let pikePushUp = Exercise(
        id: "pike_push_up",
        thaiName: "วิดพื้นพายค์ปั้นไหล่และแขน",
        englishName: "Pike Push-Up",
        shortTagline: "ดันไหล่และหลังแขนให้ช่วงบนดูกว้างและแข็งแรง",
        category: .arms,
        difficulty: .advanced,
        equipment: .bodyweight,
        primaryMuscles: [.shoulders, .triceps],
        secondaryMuscles: [.chest, .upperAbs],
        animationKind: .pikePushUp,
        defaultTarget: .reps(count: 8),
        recommendedSets: 3,
        restSeconds: 25,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจเข้า • โน้มศีรษะลงด้านหน้ามือ",
            secondHalfPhase: "หายใจออก • ดันไหล่และแขนขึ้น",
            breathingCue: "หายใจเข้าตอนโน้มลง • หายใจออกตอนดันไหล่และแขนขึ้น",
            demoSummaryThai: "หายใจเข้า โน้มศีรษะลง → หายใจออก ดันไหล่และแขนขึ้น นับหนึ่ง"
        ),
        stepsThai: [
            "เริ่มจากท่าวิดพื้น แล้วเดินเท้าเข้ามาใกล้ยกสะโพกสูงเป็นรูปตัว V คว่ำ",
            "งอศอกค่อยๆ ลดกระหม่อมลงด้านหน้าแนวฝ่ามือเล็กน้อย (เป็นรูปสามเหลี่ยม)",
            "ออกแรงดันไหล่และหลังแขนกลับขึ้นไปจุดเริ่มต้น"
        ],
        proTipThai: "มองไปที่ปลายเท้าแทนการมองพื้นด้านหน้า จะช่วยจัดแนวคอและไหล่ให้ปลอดภัย",
        avoidMistakeThai: "อย่าลงตรงกลางระหว่างมือพอดี ให้โน้มไปข้างหน้ามือเล็กน้อยเพื่อให้ศอกไม่กาง",
        caloriesEstimate: 12
    )

    // MARK: - Abs Exercises (สร้างกล้ามหน้าท้อง)

    static let abCrunch = Exercise(
        id: "ab_crunch",
        thaiName: "ครันช์หน้าท้องบน",
        englishName: "Ab Crunch",
        shortTagline: "ท่าเบสิคปั้นลอนหน้าท้องส่วนบนแบบปลอดภัยต่อหลัง",
        category: .abs,
        difficulty: .beginner,
        equipment: .bodyweight,
        primaryMuscles: [.upperAbs],
        secondaryMuscles: [.lowerAbs],
        animationKind: .abCrunch,
        defaultTarget: .reps(count: 15),
        recommendedSets: 3,
        restSeconds: 15,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจออก • ม้วนหัวไหล่ขึ้นเกร็งท้อง",
            secondHalfPhase: "หายใจเข้า • ค่อยๆ วางหลังลง",
            breathingCue: "หายใจออกตอนม้วนหัวไหล่ขึ้น • หายใจเข้าตอนวางหลังลง",
            demoSummaryThai: "หายใจออก ม้วนหัวไหล่ขึ้น → หายใจเข้า ค่อยๆ วางหลังลง นับหนึ่ง"
        ),
        stepsThai: [
            "นอนหงายชันเข่า วางฝ่าเท้าแนบพื้น มือแตะเบาๆ ข้างใบหูหรือประสานที่อก",
            "หายใจออกพร้อมม้วนหัวไหล่และสะบักลอยขึ้นจากพื้น เกร็งหน้าท้องส่วนบน",
            "ค้างด้านบน 1 วินาที แล้วค่อยๆ ผ่อนหลังลงช้าๆ โดยไม่ต้องวางหัวกระแทกพื้น"
        ],
        proTipThai: "จินตนาการว่ากำลังดึงซี่โครงเข้าหาสะโพก ไม่ต้องลุกขึ้นมานั่งสุดก็โดนท้องเต็มๆ!",
        avoidMistakeThai: "อย่าใช้มือดึงหรือกระชากต้นคอ ให้ตามองเฉียงขึ้นเพดานเสมอ",
        caloriesEstimate: 9
    )

    static let legRaise = Exercise(
        id: "leg_raise",
        thaiName: "ยกขาตรงปั้นท้องล่าง",
        englishName: "Lying Leg Raises",
        shortTagline: "กำจัดพุงหมาน้อย เน้นกล้ามหน้าท้องส่วนล่างเน้นๆ",
        category: .abs,
        difficulty: .intermediate,
        equipment: .bodyweight,
        primaryMuscles: [.lowerAbs],
        secondaryMuscles: [.upperAbs],
        animationKind: .legRaise,
        defaultTarget: .reps(count: 12),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจออก • ยกขาคู่ขึ้น",
            secondHalfPhase: "หายใจเข้า • ค่อยๆ ลดขาลงไม่แตะพื้น",
            breathingCue: "หายใจออกตอนยกขาคู่ขึ้น • หายใจเข้าตอนลดขาลงช้าๆ",
            demoSummaryThai: "หายใจออก ยกขาคู่ขึ้น → หายใจเข้า ลดขาลงไม่แตะพื้น นับหนึ่ง"
        ),
        stepsThai: [
            "นอนหงาย เหยียดขาตรง วางฝ่ามือสอดใต้สะโพกเล็กน้อยเพื่อช่วยประคองหลังล่าง",
            "เกร็งท้องกดหลังล่างให้แนบพื้น แล้วยกขาคู่ขึ้นจนตั้งฉากเกือบ 90 องศา",
            "ค่อยๆ ลดขาลงช้าๆ หยุดก่อนส้นเท้าแตะพื้นประมาณ 1 คืบ แล้วยกขึ้นใหม่"
        ],
        proTipThai: "หากรู้สึกปวดหลังล่าง ให้งอเข่าเล็กน้อยและไม่ต้องลดขาลงต่ำมากจนหลังแอ่น",
        avoidMistakeThai: "อย่าปล่อยให้หลังล่างลอยแอ่นจากพื้นตอนลดขาลง",
        caloriesEstimate: 10
    )

    static let plankHold = Exercise(
        id: "plank_hold",
        thaiName: "แพลงก์เกร็งแกนกลาง",
        englishName: "Forearm Plank",
        shortTagline: "สร้างกล้ามท้องแกนกลางให้แน่นแข็งแรงครบทุกมัด",
        category: .abs,
        difficulty: .beginner,
        equipment: .bodyweight,
        primaryMuscles: [.upperAbs, .lowerAbs],
        secondaryMuscles: [.obliques, .shoulders],
        animationKind: .plankHold,
        defaultTarget: .duration(seconds: 30),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "เกร็งท้องและก้น • หายใจเข้าลึกๆ",
            secondHalfPhase: "ลำตัวตรงเป็นเส้นเดียว • หายใจออกช้าๆ",
            breathingCue: "ห้ามกลั้นหายใจ! เกร็งท้อง+ก้น หายใจเข้าออกลึกๆ ช้าๆ",
            demoSummaryThai: "วางศอกตรงไหล่ เกร็งท้องและก้น • หายใจเข้าออกลึกๆ ช้าๆ"
        ),
        stepsThai: [
            "วางท่อนแขนแนบพื้น ให้ข้อศอกอยู่ตรงกับแนวหัวไหล่พอดี",
            "เหยียดขาตรงไปด้านหลัง ยกลำตัวขึ้นเป็นเส้นตรงตั้งแต่หัวจรดส้นเท้า",
            "แขม่วสะดือเข้าหาหลังเล็กน้อย เกร็งหน้าท้องและก้นค้างไว้จนครบเวลา"
        ],
        proTipThai: "บีบก้นเบาๆ และม้วนก้นกบเข้าด้านใน จะช่วยล็อกหลังไม่ให้แอ่นและโดนท้องมากขึ้น 2 เท่า!",
        avoidMistakeThai: "อย่าโด่งก้นสูงเกินไป หรือปล่อยเอวตกแอ่น และอย่ากลั้นหายใจ",
        caloriesEstimate: 10
    )

    static let bicycleCrunch = Exercise(
        id: "bicycle_crunch",
        thaiName: "ปั่นจักรยานอากาศ",
        englishName: "Bicycle Crunch",
        shortTagline: "ปั้นทั้งซิกแพคและร่องเอวด้านข้างพร้อมกันในท่าเดียว",
        category: .abs,
        difficulty: .intermediate,
        equipment: .bodyweight,
        primaryMuscles: [.obliques, .upperAbs],
        secondaryMuscles: [.lowerAbs],
        animationKind: .bicycleCrunch,
        defaultTarget: .reps(count: 16),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจออก • บิดไหล่หาเข่าฝั่งตรงข้าม",
            secondHalfPhase: "หายใจออก • สลับบิดอีกข้างช้าๆ",
            breathingCue: "หายใจออกสั้นๆ ชัดๆ ทุกครั้งที่บิดซ้าย-ขวา",
            demoSummaryThai: "หายใจออก บิดไหล่หาเข่าฝั่งตรงข้าม → สลับซ้ายขวา นับหนึ่ง"
        ),
        stepsThai: [
            "นอนหงาย มือแตะเบาๆ ข้างศีรษะ ยกขาทั้งสองข้างลอยจากพื้นงอเข่า 90 องศา",
            "บิดลำตัวนำหัวไหล่ขวาเข้าหาเข่าซ้าย พร้อมเหยียดขาขวาออกไปด้านหน้า",
            "สลับข้างอย่างนุ่มนวลและควบคุมจังหวะ ไม่ต้องรีบปั่นเร็วเกินไป"
        ],
        proTipThai: "ช้าแต่ชัวร์! ลองค้างจังหวะบิดฝั่งละ 1 วินาที จะรู้สึกแสบกล้ามท้องชัดเจนทันที",
        avoidMistakeThai: "อย่าหุบศอกเข้ามาแตะเข่าอย่างเดียว ต้องบิดช่วงหัวไหล่และอกขึ้นไปด้วย",
        caloriesEstimate: 11
    )

    static let russianTwist = Exercise(
        id: "russian_twist",
        thaiName: "บิดลำตัวรัสเซียนทวิสต์",
        englishName: "Russian Twist",
        shortTagline: "เน้นสร้างกล้ามข้างลำตัว (V-Line / เอวกระชับ)",
        category: .abs,
        difficulty: .beginner,
        equipment: .bodyweight,
        primaryMuscles: [.obliques],
        secondaryMuscles: [.upperAbs, .lowerAbs],
        animationKind: .russianTwist,
        defaultTarget: .reps(count: 16),
        recommendedSets: 3,
        restSeconds: 15,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "หายใจออก • บิดลำตัวไปซ้าย",
            secondHalfPhase: "หายใจออก • บิดลำตัวไปขวา",
            breathingCue: "เอนหลังตรง 45° • หายใจออกตอนบิดซ้ายและบิดขวา",
            demoSummaryThai: "เอนหลังตรง 45° • หายใจออก บิดซ้าย → บิดขวา นับหนึ่ง"
        ),
        stepsThai: [
            "นั่งชันเข่า วางส้นเท้าแตะพื้น (หรือยกลอยถ้าอยากยากขึ้น) เอนหลังตรงไปด้านหลัง 45 องศา",
            "ประสานมือไว้ด้านหน้าอก (หรือถือขวดน้ำ/ดัมเบลเพิ่มแรงต้าน)",
            "บิดช่วงอกและไหล่ไปแตะด้านข้างสะโพกซ้ายและขวาสลับกัน"
        ],
        proTipThai: "หันสายตามองตามมือที่บิดไป จะช่วยให้ลำตัวบิดได้เต็มองศาและโดนเอวเต็มๆ",
        avoidMistakeThai: "อย่าย้ายแค่มือไปมาโดยที่อกนิ่ง และอย่าปล่อยหลังงอค่อม",
        caloriesEstimate: 10
    )

    static let mountainClimber = Exercise(
        id: "mountain_climber",
        thaiName: "เมาน์เทนไคล์มเบอร์",
        englishName: "Mountain Climber",
        shortTagline: "เบิร์นไขมันหน้าท้องพร้อมกระชับท้องล่างและแขน",
        category: .abs,
        difficulty: .intermediate,
        equipment: .bodyweight,
        primaryMuscles: [.lowerAbs, .upperAbs],
        secondaryMuscles: [.obliques, .shoulders, .triceps],
        animationKind: .mountainClimber,
        defaultTarget: .duration(seconds: 30),
        recommendedSets: 3,
        restSeconds: 20,
        phaseCue: ExercisePhaseCue(
            firstHalfPhase: "แทงเข่าขวาเข้าหาอก • หายใจสม่ำเสมอ",
            secondHalfPhase: "สลับแทงเข่าซ้าย • กดสะโพกนิ่ง",
            breathingCue: "กดสะโพกนิ่ง • หายใจสม่ำเสมอ แทงเข่าขวาสลับซ้าย",
            demoSummaryThai: "แพลงก์แขนตึง กดสะโพกนิ่ง • แทงเข่าขวา สลับซ้าย"
        ),
        stepsThai: [
            "ตั้งท่าแพลงก์แขนเหยียดตรง วางฝ่ามือตรงกับแนวหัวไหล่ เกร็งท้องแน่น",
            "ดึงเข่าขวาพุ่งเข้าหาหน้าอกอย่างมั่นคง แล้วสลับดึงเข่าซ้ายเข้ามา",
            "รักษาจังหวะสม่ำเสมอ กดสะโพกให้อยู่ในระดับเดียวกับลำตัว"
        ],
        proTipThai: "หากอยากเน้นกล้ามท้องมากกว่าเหนื่อยหอบ ให้ดึงเข่าช้าๆ แล้วเกร็งค้างจังหวะเข่าชิดอก",
        avoidMistakeThai: "อย่าเด้งสะโพกขึ้นลงสูงเกินไป และอย่าถอยไหล่ไปอยู่ด้านหลังฝ่ามือ",
        caloriesEstimate: 14
    )

    static let allExercises: [Exercise] = [
        pushUp,
        diamondPushUp,
        chairDip,
        bicepCurl,
        hammerCurl,
        pikePushUp,
        abCrunch,
        legRaise,
        plankHold,
        bicycleCrunch,
        russianTwist,
        mountainClimber
    ]

    // MARK: - Guided Programs (โปรแกรมแนะนำครบเซ็ตจริง!)

    static let armBuilderProgram = WorkoutProgram(
        id: "arm_builder",
        thaiTitle: "ปั้นแขนแน่น มีกล้ามชัด",
        subtitleThai: "เน้นทั้งหน้าแขนและหลังแขน ครบ 3 เซ็ตต่อท่า ปั้นแขนกระชับมีทรง",
        badgeThai: "เน้นแขน • ยอดนิยม",
        theme: .peach,
        focusLabel: "แขน (Arms)",
        difficulty: .beginner,
        requiresDumbbell: true,
        items: [
            ProgramExerciseItem(exercise: pushUp, sets: 3, target: .reps(count: 10), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: bicepCurl, sets: 3, target: .reps(count: 12), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: chairDip, sets: 3, target: .reps(count: 12), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: hammerCurl, sets: 3, target: .reps(count: 12), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: diamondPushUp, sets: 3, target: .reps(count: 8), restAfterSeconds: 20)
        ]
    )

    static let armBodyweightProgram = WorkoutProgram(
        id: "arm_bodyweight",
        thaiTitle: "ปั้นแขนที่บ้าน (ไม่ใช้ดัมเบล)",
        subtitleThai: "บอดี้เวทล้วนๆ 3 เซ็ตต่อท่า ใช้น้ำหนักตัวกับเก้าอี้ 1 ตัว เริ่มได้ทันที",
        badgeThai: "ไม่ใช้อุปกรณ์",
        theme: .coral,
        focusLabel: "แขนล้วน",
        difficulty: .beginner,
        requiresDumbbell: false,
        items: [
            ProgramExerciseItem(exercise: pushUp, sets: 3, target: .reps(count: 10), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: chairDip, sets: 3, target: .reps(count: 12), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: diamondPushUp, sets: 3, target: .reps(count: 8), restAfterSeconds: 25),
            ProgramExerciseItem(exercise: pikePushUp, sets: 3, target: .reps(count: 8), restAfterSeconds: 20)
        ]
    )

    static let absSculptProgram = WorkoutProgram(
        id: "abs_sculpt",
        thaiTitle: "ปั้นซิกแพค หน้าท้องแบนชัด",
        subtitleThai: "ครบทั้งท้องบน ท้องล่าง และเอว 3 เซ็ตต่อท่า พร้อมโค้ชช่วยนับ",
        badgeThai: "เน้นหน้าท้อง",
        theme: .sky,
        focusLabel: "หน้าท้อง (Abs)",
        difficulty: .beginner,
        requiresDumbbell: false,
        items: [
            ProgramExerciseItem(exercise: abCrunch, sets: 3, target: .reps(count: 15), restAfterSeconds: 15),
            ProgramExerciseItem(exercise: legRaise, sets: 3, target: .reps(count: 12), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: russianTwist, sets: 3, target: .reps(count: 16), restAfterSeconds: 15),
            ProgramExerciseItem(exercise: bicycleCrunch, sets: 3, target: .reps(count: 16), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: plankHold, sets: 3, target: .duration(seconds: 30), restAfterSeconds: 20)
        ]
    )

    static let armAndAbsComboProgram = WorkoutProgram(
        id: "arm_abs_combo",
        thaiTitle: "แขน + หน้าท้อง ครบจบเซ็ตเดียว",
        subtitleThai: "สลับแขนกับหน้าท้อง 2 เซ็ตต่อท่า (รวม 16 เซ็ต) ปั้นหุ่นครบทุกมัด",
        badgeThai: "ครบจบ • แนะนำ",
        theme: .lavender,
        focusLabel: "แขน + ท้อง",
        difficulty: .intermediate,
        requiresDumbbell: false,
        items: [
            ProgramExerciseItem(exercise: pushUp, sets: 2, target: .reps(count: 10), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: abCrunch, sets: 2, target: .reps(count: 15), restAfterSeconds: 15),
            ProgramExerciseItem(exercise: chairDip, sets: 2, target: .reps(count: 12), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: legRaise, sets: 2, target: .reps(count: 12), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: diamondPushUp, sets: 2, target: .reps(count: 8), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: bicycleCrunch, sets: 2, target: .reps(count: 16), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: mountainClimber, sets: 2, target: .duration(seconds: 30), restAfterSeconds: 20),
            ProgramExerciseItem(exercise: plankHold, sets: 2, target: .duration(seconds: 35), restAfterSeconds: 15)
        ]
    )

    static let quickWakeupProgram = WorkoutProgram(
        id: "quick_wakeup",
        thaiTitle: "ปลุกกล้ามเร่งด่วน (2 เซ็ต/ท่า)",
        subtitleThai: "เวลาน้อยแต่อยากฟิต 4 ท่าง่ายๆ ท่าละ 2 เซ็ต ปลุกแขนและหน้าท้องตอนเช้า",
        badgeThai: "มือใหม่ • ไวมาก",
        theme: .mint,
        focusLabel: "แขน + ท้อง",
        difficulty: .beginner,
        requiresDumbbell: false,
        items: [
            ProgramExerciseItem(exercise: pushUp, sets: 2, target: .reps(count: 8), restAfterSeconds: 15),
            ProgramExerciseItem(exercise: abCrunch, sets: 2, target: .reps(count: 12), restAfterSeconds: 15),
            ProgramExerciseItem(exercise: russianTwist, sets: 2, target: .reps(count: 14), restAfterSeconds: 15),
            ProgramExerciseItem(exercise: plankHold, sets: 2, target: .duration(seconds: 25), restAfterSeconds: 15)
        ]
    )

    static let allPrograms: [WorkoutProgram] = [
        armAndAbsComboProgram,
        armBuilderProgram,
        absSculptProgram,
        armBodyweightProgram,
        quickWakeupProgram
    ]

    static func singleExerciseProgram(for exercise: Exercise) -> WorkoutProgram {
        WorkoutProgram(
            id: "single_\(exercise.id)",
            thaiTitle: "ฝึกเดี่ยว: \(exercise.thaiName)",
            subtitleThai: "\(exercise.recommendedSets) เซ็ต • \(exercise.shortTagline)",
            badgeThai: exercise.category.thaiTitle,
            theme: exercise.category == .arms ? .peach : .sky,
            focusLabel: exercise.category.thaiTitle,
            difficulty: exercise.difficulty,
            requiresDumbbell: exercise.equipment == .dumbbell,
            items: [
                ProgramExerciseItem(
                    exercise: exercise,
                    sets: exercise.recommendedSets,
                    target: exercise.defaultTarget,
                    restAfterSeconds: exercise.restSeconds
                )
            ]
        )
    }
}
