import 'package:flutter/material.dart';

class StorySection {
  final String heading;
  final String body;
  const StorySection({required this.heading, required this.body});
}

class ProphetStory {
  final String name;
  final String arabicName;
  final String title;
  final String era;
  final Color color;
  final List<StorySection> sections;
  final List<String> lessons;
  final List<String> quranReferences;
  final int order;

  const ProphetStory({
    required this.name,
    required this.arabicName,
    required this.title,
    required this.era,
    required this.color,
    required this.sections,
    required this.lessons,
    required this.quranReferences,
    required this.order,
  });
}

class ProphetStoriesService {
  static const List<ProphetStory> _stories = [
    ProphetStory(
      name: 'Adam (AS)',
      arabicName: 'آدم',
      title: 'The First Human',
      era: 'The Beginning',
      color: Color(0xFF2E7D32),
      order: 1,
      sections: [
        StorySection(
          heading: 'Creation',
          body: 'Allah created Adam from clay, fashioning him with His own hands. He breathed into him from His soul, making him a living being. Adam was taught the names of all things, knowledge that even the angels did not possess.',
        ),
        StorySection(
          heading: 'The Test in Paradise',
          body: 'Allah placed Adam and his wife Hawwa in Paradise, permitting them everything except approaching one tree. Iblis (Satan) whispered to them, deceiving them into eating from the forbidden tree. They were sent down to Earth as a consequence.',
        ),
        StorySection(
          heading: 'Life on Earth',
          body: 'Adam repented sincerely, and Allah accepted his repentance. He became the first prophet, teaching his children to worship Allah alone. He lived for 930 years, watching his descendants spread across the Earth.',
        ),
        StorySection(
          heading: 'The First Murder',
          body: 'Adam had two sons: Qabil (Cain) and Habil (Abel). When their offerings were rejected and accepted respectively, Qabil killed his brother Habil in jealousy. This was the first human death on Earth.',
        ),
      ],
      lessons: [
        'Repentance is always accepted by Allah, no matter the sin.',
        'Knowledge is a gift that elevates humans above angels.',
        'Temptation is a test — stay firm on what Allah has forbidden.',
        'Jealousy destroys brotherhood and leads to grave sins.',
      ],
      quranReferences: [
        'Surah Al-Baqarah (2): 30-39',
        'Surah Al-A\'raf (7): 11-27',
        'Surah Sad (38): 71-85',
        'Surah Al-Ma\'idah (5): 27-31',
      ],
    ),
    ProphetStory(
      name: 'Nuh (AS)',
      arabicName: 'نوح',
      title: 'The Ark of Salvation',
      era: 'c. 3000 BCE',
      color: Color(0xFF1565C0),
      order: 2,
      sections: [
        StorySection(
          heading: 'The Mission',
          body: 'Nuh was sent to a people who had fallen into idolatry, worshipping Wadd, Suwa, Yaghuth, Yauq, and Nasr. He called them to worship Allah alone for 950 years, but only a few believed.',
        ),
        StorySection(
          heading: 'Building the Ark',
          body: 'When his people rejected him utterly, Allah commanded Nuh to build an ark. He built it under the mockery of his people, who laughed at him building a ship in a dry land far from any sea.',
        ),
        StorySection(
          heading: 'The Great Flood',
          body: 'When the command came, water poured from the sky and gushed from the earth. Nuh took believers and pairs of every animal onto the ark. His own son and wife refused to board and drowned. The flood destroyed all disbelievers.',
        ),
        StorySection(
          heading: 'After the Flood',
          body: 'The ark rested on Mount Judi. Nuh and his followers disembarked to begin human civilization anew. He laid down laws for his descendants and warned them against returning to idolatry.',
        ),
      ],
      lessons: [
        'Persistence in da\'wah — 950 years without giving up.',
        'Obedience to Allah\'s commands, even when they seem strange.',
        'Family ties do not guarantee faith — each person is responsible.',
        'Allah\'s punishment is real and comes suddenly.',
      ],
      quranReferences: [
        'Surah Nuh (71): 1-28',
        'Surah Hud (11): 25-49',
        'Surah Al-Mu\'minun (23): 23-30',
        'Surah Al-Qamar (54): 9-17',
      ],
    ),
    ProphetStory(
      name: 'Hud (AS)',
      arabicName: 'هود',
      title: 'The People of \'Ad',
      era: 'c. 2500 BCE',
      color: Color(0xFFE65100),
      order: 3,
      sections: [
        StorySection(
          heading: 'A Mighty Civilization',
          body: 'The people of \'Ad were tall, strong, and wealthy. They built monumental structures and were unmatched in their time. But their power made them arrogant, and they forgot Allah who gave them everything.',
        ),
        StorySection(
          heading: 'Hud\'s Message',
          body: 'Hud called them to worship Allah alone, reminding them of His blessings. He warned them that their wealth and power could not save them from Allah\'s punishment. They mocked him and called him a fool.',
        ),
        StorySection(
          heading: 'The Drought',
          body: 'When they refused, a severe drought struck their land. They waited for rain, but instead came a furious wind that blasted everything for eight days and seven nights. Their civilization was leveled completely.',
        ),
        StorySection(
          heading: 'The Remnant',
          body: 'Only Hud and the few believers were saved. The ruins of \'Ad became a warning sign for later generations. The story is mentioned repeatedly in the Quran as a lesson in humility.',
        ),
      ],
      lessons: [
        'Wealth and power are temporary — arrogance leads to destruction.',
        'Never mock those who call to truth.',
        'Allah\'s blessings should inspire gratitude, not pride.',
        'Even mighty civilizations can be erased overnight.',
      ],
      quranReferences: [
        'Surah Hud (11): 50-60',
        'Surah Al-A\'raf (7): 65-72',
        'Surah Ash-Shu\'ara (26): 123-140',
        'Surah Al-Haqqah (69): 6-8',
      ],
    ),
    ProphetStory(
      name: 'Salih (AS)',
      arabicName: 'صالح',
      title: 'The She-Camel of Allah',
      era: 'c. 2000 BCE',
      color: Color(0xFF6A1B9A),
      order: 4,
      sections: [
        StorySection(
          heading: 'The People of Thamud',
          body: 'Thamud inherited the land after \'Ad. They carved beautiful homes into mountains and built fine palaces. Like \'Ad before them, they grew arrogant and forgot Allah.',
        ),
        StorySection(
          heading: 'The She-Camel',
          body: 'Salih challenged them to produce a she-camel from a rock as a sign. The camel emerged and was a miraculous creature — it drank all the water one day and gave milk for all. The people were ordered to let it graze freely and not harm it.',
        ),
        StorySection(
          heading: 'The Defiance',
          body: 'Despite the clear miracle, a group of men plotted and killed the she-camel. Salih warned them that they had only three days before punishment.',
        ),
        StorySection(
          heading: 'The Earthquake',
          body: 'On the third day, a mighty earthquake struck. The entire civilization was destroyed, leaving only Salih and his followers. The carved homes remained as silent testimony.',
        ),
      ],
      lessons: [
        'Miracles demand belief, not defiance.',
        'Harming what Allah has made sacred brings swift punishment.',
        'The arrogant can see the truth and still reject it.',
        'Warnings have deadlines — do not wait.',
      ],
      quranReferences: [
        'Surah Hud (11): 61-68',
        'Surah Al-A\'raf (7): 73-79',
        'Surah Ash-Shams (91): 11-15',
        'Surah Al-Qamar (54): 23-31',
      ],
    ),
    ProphetStory(
      name: 'Ibrahim (AS)',
      arabicName: 'إبراهيم',
      title: 'The Friend of Allah (Khalilullah)',
      era: 'c. 2000 BCE',
      color: Color(0xFF1B5E20),
      order: 5,
      sections: [
        StorySection(
          heading: 'The Search for Truth',
          body: 'Ibrahim was born in a family of idol worshippers. Even as a young man, he rejected the idols and sought the true Creator. He observed the stars, moon, and sun, recognizing they were not gods. His heart found certainty in Allah alone.',
        ),
        StorySection(
          heading: 'Breaking the Idols',
          body: 'When his people were away at a festival, Ibrahim destroyed all the idols except the largest one, placing the axe in its hands. When confronted, he told them to ask the remaining idol. His people realized the idols could not speak or defend themselves.',
        ),
        StorySection(
          heading: 'The Fire of Nimrod',
          body: 'Ibrahim was thrown into a massive fire by Nimrod\'s order. But Allah commanded the fire to be cool and safe for him. He emerged unharmed, a living miracle.',
        ),
        StorySection(
          heading: 'Migration and the Kaaba',
          body: 'Ibrahim migrated to Canaan and then to Makkah with his wife Hajar and son Ismail. He rebuilt the Kaaba with Ismail\'s help, the first house of worship for Allah on Earth.',
        ),
        StorySection(
          heading: 'The Ultimate Test',
          body: 'Allah commanded Ibrahim to sacrifice his beloved son Ismail. Both father and son submitted willingly. As Ibrahim raised the knife, Allah replaced Ismail with a ram. This act of submission is commemorated every Eid al-Adha.',
        ),
      ],
      lessons: [
        'True faith means submitting completely, even to the hardest commands.',
        'Reason and observation lead to the truth of one God.',
        'Allah protects those who stand for truth, even in fire.',
        'Sacrifice for Allah is rewarded beyond measure.',
        'A father\'s faith shapes the next generation.',
      ],
      quranReferences: [
        'Surah Ibrahim (14): 35-41',
        'Surah Al-Anbiya (21): 51-70',
        'Surah As-Saffat (37): 83-113',
        'Surah Al-Baqarah (2): 124-133',
        'Surah Maryam (19): 41-50',
      ],
    ),
    ProphetStory(
      name: 'Lut (AS)',
      arabicName: 'لوط',
      title: 'The Destroyed Cities',
      era: 'c. 1900 BCE',
      color: Color(0xFFC62828),
      order: 6,
      sections: [
        StorySection(
          heading: 'The People of Sodom',
          body: 'Lut was sent to the cities of Sodom and Gomorrah. His people practiced the first homosexual acts, highway robbery, and open immorality. Lut warned them to fear Allah and follow the natural way.',
        ),
        StorySection(
          heading: 'The Angels Arrive',
          body: 'Allah sent angels disguised as handsome young men to Lut. The men of the city surrounded Lut\'s house demanding the guests. Lut tried to protect them, offering his daughters in marriage instead, but they refused.',
        ),
        StorySection(
          heading: 'The Destruction',
          body: 'The angels revealed themselves and told Lut to leave with his family by night, not looking back. His wife disobeyed and looked back. Allah rained stones of baked clay, completely overturning the cities. The area became the Dead Sea.',
        ),
      ],
      lessons: [
        'Allah\'s boundaries on morality are not negotiable.',
        'Protecting guests is a sacred duty.',
        'Do not look back at what Allah has destroyed.',
        'Even a prophet\'s spouse can be lost — faith is individual.',
      ],
      quranReferences: [
        'Surah Hud (11): 77-83',
        'Surah Al-Hijr (15): 51-79',
        'Surah As-Saffat (37): 133-138',
        'Surah Al-A\'raf (7): 80-84',
      ],
    ),
    ProphetStory(
      name: 'Ismail (AS)',
      arabicName: 'إسماعيل',
      title: 'The Sacrificial Son',
      era: 'c. 1900 BCE',
      color: Color(0xFF00838F),
      order: 7,
      sections: [
        StorySection(
          heading: 'Left in the Desert',
          body: 'Ibrahim left baby Ismail and his mother Hajar in the barren valley of Makkah by Allah\'s command. When their water ran out, Hajar ran between the hills of Safa and Marwa seven times seeking help. Allah caused the spring of Zamzam to burst forth from the ground.',
        ),
        StorySection(
          heading: 'Growing Up',
          body: 'Ismail grew up in Makkah, learning Arabic from the Jurhum tribe. He married into the tribe and became a respected leader. He helped his father rebuild the Kaaba when he was old enough.',
        ),
        StorySection(
          heading: 'The Sacrifice',
          body: 'When Ismail was old enough to work with his father, Ibrahim told him of the dream commanding his sacrifice. Ismail replied: "O my father, do as you are commanded." Allah replaced him with a ram, honoring both their submission.',
        ),
        StorySection(
          heading: 'Legacy',
          body: 'Ismail is the ancestor of the Prophet Muhammad ﷺ through the lineage of Adnan. The Sa\'i between Safa and Marwa is part of Hajj and Umrah, commemorating Hajar\'s desperate search for water.',
        ),
      ],
      lessons: [
        'Trust in Allah\'s plan, even when it seems impossible.',
        'Patience in hardship brings miraculous results (Zamzam).',
        'Obedience to parents is obedience to Allah.',
        'Sacrifice is central to faith — Eid al-Adha remembers this.',
      ],
      quranReferences: [
        'Surah As-Saffat (37): 102-107',
        'Surah Ibrahim (14): 39',
        'Surah Maryam (19): 54-55',
        'Surah Al-Baqarah (2): 125-129',
      ],
    ),
    ProphetStory(
      name: 'Ishaq (AS)',
      arabicName: 'إسحاق',
      title: 'The Glad Tidings',
      era: 'c. 1800 BCE',
      color: Color(0xFF2E7D32),
      order: 8,
      sections: [
        StorySection(
          heading: 'The Miracle Birth',
          body: 'Angels visited Ibrahim and Sarah to give glad tidings of a wise son, Ishaq. Sarah was old and barren, so she laughed in astonishment. The angels reassured her that Allah\'s promise was true.',
        ),
        StorySection(
          heading: 'His Life',
          body: 'Ishaq was born as promised. He grew up righteous and continued his father\'s mission of monotheism. He settled in Canaan and was known for his wisdom and devotion.',
        ),
        StorySection(
          heading: 'His Descendants',
          body: 'Ishaq had twin sons: Esau (Al-Eis) and Yaqub (AS). Yaqub inherited the prophetic mission and his descendants became the Children of Israel. All the prophets of Bani Israel descended from Ishaq\'s line.',
        ),
      ],
      lessons: [
        'Allah\'s promises always come true, even when impossible.',
        'Never despair of Allah\'s mercy, regardless of circumstances.',
        'The righteous leave lasting legacies through their children.',
      ],
      quranReferences: [
        'Surah Hud (11): 71',
        'Surah As-Saffat (37): 112-113',
        'Surah Maryam (19): 49',
        'Surah Al-Hijr (15): 53-55',
      ],
    ),
    ProphetStory(
      name: 'Yaqub (AS)',
      arabicName: 'يعقوب',
      title: 'Israel — Father of the Tribes',
      era: 'c. 1800 BCE',
      color: Color(0xFF4527A0),
      order: 9,
      sections: [
        StorySection(
          heading: 'The Twelve Sons',
          body: 'Yaqub was given the title "Israel" by Allah. He had twelve sons who became the twelve tribes of Bani Israel. His youngest and most beloved was Yusuf, born from his beloved wife Rachel.',
        ),
        StorySection(
          heading: 'Loss of Yusuf',
          body: 'Yaqub\'s older sons were jealous of Yusuf. They plotted to get rid of him, throwing him into a well and telling Yaqub that a wolf had eaten him. Yaqub was devastated but held onto patience and trust in Allah.',
        ),
        StorySection(
          heading: 'Years of Patience',
          body: 'For years Yaqub grieved, his eyes turning white from weeping. He never stopped believing Yusuf was alive. His other sons mocked his grief, but he remained patient and turned to Allah.',
        ),
        StorySection(
          heading: 'The Reunion',
          body: 'Allah reunited Yaqub with Yusuf in Egypt, where Yusuf had become a minister. Yaqub and his entire family migrated to Egypt, and the family was restored. Yaqub gave his sons final advice before his death: worship Allah alone.',
        ),
      ],
      lessons: [
        'Patience (Sabr) in the face of devastating loss is the mark of a believer.',
        'Never lose hope in Allah, even when all evidence says otherwise.',
        'Jealousy among siblings destroys families.',
        'Allah reunites what He has tested you with, in His own time.',
      ],
      quranReferences: [
        'Surah Yusuf (12): throughout',
        'Surah Al-Baqarah (2): 132-133',
        'Surah Maryam (19): 49-50',
        'Surah Hud (11): 71',
      ],
    ),
    ProphetStory(
      name: 'Yusuf (AS)',
      arabicName: 'يوسف',
      title: 'The Most Beautiful Story',
      era: 'c. 1700 BCE',
      color: Color(0xFFFFB300),
      order: 10,
      sections: [
        StorySection(
          heading: 'The Dream',
          body: 'Yusuf saw eleven stars, the sun, and the moon prostrating to him. His father Yaqub warned him not to tell his brothers, fearing their jealousy. But the brothers already resented him.',
        ),
        StorySection(
          heading: 'The Well and Slavery',
          body: 'The brothers threw Yusuf into a well and returned with his blood-stained shirt. A caravan found him and sold him into slavery in Egypt. He was purchased by Al-Aziz, a high official.',
        ),
        StorySection(
          heading: 'The False Accusation',
          body: 'Al-Aziz\'s wife, Zulaikha, tried to seduce Yusuf. When he refused, she had him imprisoned. In prison, he interpreted dreams for fellow prisoners, including two of the Pharaoh\'s servants.',
        ),
        StorySection(
          heading: 'Rise to Power',
          body: 'Years later, Pharaoh had a dream no one could interpret. The released prisoner remembered Yusuf. Yusuf interpreted it: seven years of plenty followed by seven years of famine. Pharaoh made him minister of agriculture and economy.',
        ),
        StorySection(
          heading: 'The Reunion',
          body: 'During the famine, Yusuf\'s brothers came to Egypt for grain. Yusuf recognized them but they did not recognize him. After a series of tests and emotional encounters, he revealed himself. The entire family moved to Egypt.',
        ),
      ],
      lessons: [
        'Taqwa (God-consciousness) protects you in the hardest moments.',
        'Patience through injustice — prison was better than sin for Yusuf.',
        'Allah elevates the patient from the lowest pit to the highest position.',
        'Forgiveness is greater than revenge — Yusuf forgave his brothers.',
        'Dreams can be meaningful — seek Allah\'s guidance in understanding them.',
      ],
      quranReferences: [
        'Surah Yusuf (12): 1-101 (entire surah is his story)',
        'Surah Al-An\'am (6): 84',
        'Surah Ghafir (40): 34',
      ],
    ),
    ProphetStory(
      name: 'Shu\'ayb (AS)',
      arabicName: 'شعيب',
      title: 'The Eloquent Prophet',
      era: 'c. 1500 BCE',
      color: Color(0xFF558B2F),
      order: 11,
      sections: [
        StorySection(
          heading: 'The People of Madyan',
          body: 'Shu\'ayb was sent to the people of Madyan, who were merchants known for cheating in trade — giving short measure, using false scales, and exploiting the poor.',
        ),
        StorySection(
          heading: 'The Message',
          body: 'Shu\'ayb called them to worship Allah alone and to deal justly in trade. He warned them not to deprive people of their rights and not to cause corruption in the land. They mocked him as being "soft" and foolish.',
        ),
        StorySection(
          heading: 'The Threat',
          body: 'When they refused, Shu\'ayb warned them of Allah\'s punishment. They challenged him to bring it if he was truthful. Some threatened to expel him and the believers.',
        ),
        StorySection(
          heading: 'The Punishment',
          body: 'A scorching heat overtook them for seven days. When they sought relief, a mighty blast (earthquake) struck and they fell dead in their homes. Only Shu\'ayb and the believers were saved.',
        ),
      ],
      lessons: [
        'Economic injustice is a sin Allah punishes severely.',
        'Honest trade is a religious obligation, not just good ethics.',
        'Stand for justice even when the majority opposes you.',
        'Arrogance before a prophet invites destruction.',
      ],
      quranReferences: [
        'Surah Hud (11): 84-95',
        'Surah Al-A\'raf (7): 85-93',
        'Surah Ash-Shu\'ara (26): 176-191',
        'Surah Al-Ankabut (29): 36-37',
      ],
    ),
    ProphetStory(
      name: 'Ayyub (AS)',
      arabicName: 'أيوب',
      title: 'The Prophet of Patience',
      era: 'c. 1500 BCE',
      color: Color(0xFF795548),
      order: 12,
      sections: [
        StorySection(
          heading: 'The Blessings',
          body: 'Ayyub was a wealthy, respected man with a large family, extensive lands, and great health. He was a devoted servant of Allah, grateful for every blessing.',
        ),
        StorySection(
          heading: 'The Tests',
          body: 'Allah tested Ayyub severely. He lost all his wealth, all his children died, and then a painful disease afflicted his body. Only his wife remained, and even she began to lose patience. Yet Ayyub never complained.',
        ),
        StorySection(
          heading: 'The Supplication',
          body: 'After years of suffering, Ayyub called out: "Indeed, adversity has touched me, and You are the Most Merciful of the merciful." He did not curse or lose faith — he appealed to Allah\'s mercy.',
        ),
        StorySection(
          heading: 'The Recovery',
          body: 'Allah commanded Ayyub to strike the ground with his foot. A spring of cold water emerged, and he bathed and drank from it, curing all his diseases. Allah restored his family twofold and returned his wealth multiplied.',
        ),
      ],
      lessons: [
        'True patience is remaining grateful even when everything is taken.',
        'Allah tests those He loves — the test is temporary, the reward eternal.',
        'Never question Allah\'s wisdom in hardship.',
        'After patience comes restoration, often better than before.',
      ],
      quranReferences: [
        'Surah Sad (38): 41-44',
        'Surah Al-Anbiya (21): 83-84',
        'Surah Hud (11): 45',
      ],
    ),
    ProphetStory(
      name: 'Musa (AS)',
      arabicName: 'موسى',
      title: 'The One Who Spoke to Allah (Kalimullah)',
      era: 'c. 1400 BCE',
      color: Color(0xFF283593),
      order: 13,
      sections: [
        StorySection(
          heading: 'The Birth and the River',
          body: 'Pharaoh ordered all male Israelite newborns killed. Musa\'s mother, inspired by Allah, placed baby Musa in a basket on the Nile. The basket reached Pharaoh\'s palace, and Pharaoh\'s wife Asiya adopted him. Musa\'s sister arranged for their mother to nurse him.',
        ),
        StorySection(
          heading: 'The Flight to Madyan',
          body: 'As a young man, Musa intervened in a fight and accidentally killed an Egyptian. Fearing Pharaoh, he fled to Madyan where he helped the daughters of Shu\'ayb water their flock. He married one of them and lived there for years.',
        ),
        StorySection(
          heading: 'The Burning Bush',
          body: 'On his return journey to Egypt, Musa saw a fire on Mount Tur. Allah spoke to him from the bush, giving him prophethood and commanding him to confront Pharaoh. He was given two miracles: his staff that turned into a serpent, and his hand that turned white and shone.',
        ),
        StorySection(
          heading: 'Confronting Pharaoh',
          body: 'Musa and his brother Harun went to Pharaoh, calling him to worship Allah. Pharaoh mocked them and assembled his magicians. When the magicians saw Musa\'s staff swallow their illusions, they believed in Allah. Pharaoh threatened to kill them, but they refused to recant.',
        ),
        StorySection(
          heading: 'The Exodus and the Sea',
          body: 'After Pharaoh refused repeated warnings, Allah sent ten signs upon Egypt. Musa led Bani Israel out of Egypt, but Pharaoh and his army pursued them. Allah parted the sea for Musa and his people. Pharaoh followed and drowned as the sea closed on him.',
        ),
        StorySection(
          heading: 'The Torah and the Golden Calf',
          body: 'Musa went to Mount Sinai to receive the Torah. He was gone forty days. In his absence, a man named As-Samiri made a golden calf from the people\'s jewelry, and many worshipped it. Musa returned furious, destroyed the calf, and called the people to repentance.',
        ),
        StorySection(
          heading: 'The Wilderness Years',
          body: 'For forty years, Bani Israel wandered the desert. They were ungrateful and rebellious, constantly complaining despite manna and quail from heaven. Musa remained patient, guiding them until they reached the borders of the Holy Land.',
        ),
      ],
      lessons: [
        'Trust Allah\'s plan for your life, even when it looks dangerous.',
        'Speaking truth to power is the highest courage.',
        'Miracles do not create faith in the stubborn-hearted.',
        'Gratitude is essential — Bani Israel saw miracles yet complained.',
        'Patience with a difficult community is the test of leadership.',
      ],
      quranReferences: [
        'Surah Al-Qasas (28): 1-44',
        'Surah Taha (20): 9-79',
        'Surah Ash-Shu\'ara (26): 10-68',
        'Surah Al-A\'raf (7): 103-171',
        'Surah Al-Baqarah (2): 49-61',
      ],
    ),
    ProphetStory(
      name: 'Harun (AS)',
      arabicName: 'هارون',
      title: 'The Supportive Brother',
      era: 'c. 1400 BCE',
      color: Color(0xFF3949AB),
      order: 14,
      sections: [
        StorySection(
          heading: 'The Partner in Prophethood',
          body: 'When Allah gave Musa prophethood, Musa asked for his brother Harun as a helper, since Harun was more eloquent. Allah granted this and made Harun a prophet alongside Musa.',
        ),
        StorySection(
          heading: 'During Musa\'s Absence',
          body: 'When Musa went to Mount Sinai, he left Harun in charge. The people pressured Harun to allow the golden calf. Harun tried to stop them but was outnumbered and feared division. He preserved the true believers and waited for Musa.',
        ),
        StorySection(
          heading: 'His Legacy',
          body: 'Harun served as Musa\'s right hand throughout their mission. He spoke to Pharaoh, performed miracles alongside Musa, and supported the community. He died during the wilderness years, and Musa mourned him deeply.',
        ),
      ],
      lessons: [
        'Supporting your sibling in righteousness is a noble act.',
        'Eloquence and wisdom are gifts for da\'wah.',
        'Sometimes holding the line is all you can do until help arrives.',
        'A strong team is stronger than a single hero.',
      ],
      quranReferences: [
        'Surah Taha (20): 30-37',
        'Surah Al-A\'raf (7): 122',
        'Surah Maryam (19): 53',
        'Surah Al-Furqan (25): 35',
      ],
    ),
    ProphetStory(
      name: 'Dhul-Kifl (AS)',
      arabicName: 'ذو الكفل',
      title: 'The Patient One',
      era: 'c. 1400 BCE',
      color: Color(0xFF5D4037),
      order: 15,
      sections: [
        StorySection(
          heading: 'The Three Conditions',
          body: 'A prophet of Bani Israel offered three conditions for anyone to take over his mission after him: fast all day, pray all night, and never become angry. Dhul-Kifl accepted all three.',
        ),
        StorySection(
          heading: 'His Life',
          body: 'Dhul-Kifl fulfilled all three conditions perfectly. He was known for his patience, his devotion, and his complete control over anger. Allah honored him with prophethood.',
        ),
      ],
      lessons: [
        'Patience and anger management are signs of prophetic character.',
        'Commitment to difficult spiritual disciplines elevates you.',
        'Few are willing to take on hard commitments — be among the few.',
      ],
      quranReferences: [
        'Surah Al-Anbiya (21): 85-86',
        'Surah Sad (38): 48',
      ],
    ),
    ProphetStory(
      name: 'Dawud (AS)',
      arabicName: 'داود',
      title: 'The Psalmist King',
      era: 'c. 1000 BCE',
      color: Color(0xFFD84315),
      order: 16,
      sections: [
        StorySection(
          heading: 'The Young Warrior',
          body: 'Dawud was a young shepherd when the army of Bani Israel faced the army of Jalut (Goliath). The giant champion Jalut challenged any Israelite to single combat. Dawud, small but brave, accepted.',
        ),
        StorySection(
          heading: 'Defeating Jalut',
          body: 'Dawud used his sling with a stone, guided by Allah. The stone struck Jalut\'s forehead, and the giant fell. Dawud finished him, and the enemy army fled. This victory made Dawud a hero.',
        ),
        StorySection(
          heading: 'The King and Prophet',
          body: 'Allah made Dawud both king and prophet. He ruled justly, built a strong kingdom, and was given the Zabur (Psalms). He recited the Zabur with a beautiful voice; mountains and birds joined him in praise of Allah.',
        ),
        StorySection(
          heading: 'The Case of the Ewes',
          body: 'Two men came to Dawud for judgment: one had ninety-nine ewes, the other had one. The first took the one ewe. Dawud judged correctly, then realized Allah was testing him. He fell prostrate in repentance, and Allah forgave him.',
        ),
        StorySection(
          heading: 'His Legacy',
          body: 'Dawud was given knowledge of armor-making and was known for his physical strength. His son Sulayman inherited the kingdom. The Psalms (Zabur) remain a testament to his devotion.',
        ),
      ],
      lessons: [
        'Courage is not about size — it is about trust in Allah.',
        'Justice is the highest duty of leadership.',
        'Repentance after mistakes is beloved to Allah.',
        'Allah gives beauty and strength as gifts to be used in worship.',
      ],
      quranReferences: [
        'Surah Al-Baqarah (2): 251',
        'Surah Sad (38): 17-26',
        'Surah Sad (38): 30',
        'Surah Al-Anbiya (21): 78-79',
      ],
    ),
    ProphetStory(
      name: 'Sulayman (AS)',
      arabicName: 'سليمان',
      title: 'The King of Men, Jinn, and Animals',
      era: 'c. 950 BCE',
      color: Color(0xFFFF8F00),
      order: 17,
      sections: [
        StorySection(
          heading: 'The Wise Request',
          body: 'Allah offered Sulayman anything he wanted. He asked for wisdom and knowledge to judge his people. Allah gave him not only wisdom but also a kingdom the like of which would never be seen again.',
        ),
        StorySection(
          heading: 'The Kingdom',
          body: 'Sulayman ruled over humans, jinn, animals, and the wind. The jinn built palaces and structures for him. He understood the language of birds and animals. His army included men, jinn, and birds organized in ranks.',
        ),
        StorySection(
          heading: 'The Hoopoe and the Queen',
          body: 'Sulayman noticed the hoopoe bird was missing. The bird returned with news of the Queen of Sheba (Bilqis), who ruled a wealthy kingdom but worshipped the sun. Sulayman invited her to submit to Allah.',
        ),
        StorySection(
          heading: 'The Queen\'s Visit',
          body: 'Bilqis visited Sulayman\'s court and was amazed by his wisdom and the glass floor she mistook for water. She declared: "My Lord, I have wronged myself, and I submit with Sulayman to Allah, the Lord of the worlds."',
        ),
        StorySection(
          heading: 'The Final Test',
          body: 'Despite his vast kingdom, Sulayman remembered to be grateful. When death came, he was leaning on his staff. The termites ate the staff, and he fell — only then did the jinn realize he had died. He had been dead while they continued working, unaware.',
        ),
      ],
      lessons: [
        'Wisdom is greater than wealth or power — ask Allah for it.',
        'Even the most powerful king is a servant of Allah.',
        'True leadership includes all of creation, not just humans.',
        'Death comes to all — the greatest kingdom ends.',
        'Invite others to truth with wisdom, not force.',
      ],
      quranReferences: [
        'Surah An-Naml (27): 15-44',
        'Surah Saba (34): 12-14',
        'Surah Sad (38): 30-40',
        'Surah Al-Anbiya (21): 78-82',
      ],
    ),
    ProphetStory(
      name: 'Yunus (AS)',
      arabicName: 'يونس',
      title: 'The Man of the Whale',
      era: 'c. 800 BCE',
      color: Color(0xFF0277BD),
      order: 18,
      sections: [
        StorySection(
          heading: 'The Mission to Nineveh',
          body: 'Yunus was sent to the people of Nineveh, a great city in Assyria. He called them to Allah, but they rejected him. In frustration, he left the city before Allah\'s permission.',
        ),
        StorySection(
          heading: 'The Whale',
          body: 'Yunus boarded a ship. A storm arose, and the crew cast lots to throw someone overboard. It fell on Yunus. He was swallowed by a massive whale. In the darkness of the whale\'s belly, he cried out to Allah.',
        ),
        StorySection(
          heading: 'The Supplication',
          body: 'Yunus made the famous dua: "There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers." Allah accepted his repentance and the whale cast him onto the shore, weak and ill.',
        ),
        StorySection(
          heading: 'Return to Nineveh',
          body: 'Allah caused a gourd plant to grow over Yunus for shade as he recovered. He returned to Nineveh, and this time the people — over a hundred thousand — believed in Allah. They were saved from punishment.',
        ),
      ],
      lessons: [
        'Never abandon your mission without Allah\'s permission.',
        'Repentance with sincerity is accepted from any place — even a whale\'s belly.',
        'The dua of Yunus is a powerful supplication for any distress.',
        'People can change — the same city that rejected him later believed.',
        'Do not give up on people, even when frustrated.',
      ],
      quranReferences: [
        'Surah Yunus (10): 98',
        'Surah As-Saffat (37): 139-148',
        'Surah Al-Anbiya (21): 87-88',
        'Surah Al-Qalam (68): 48-50',
      ],
    ),
    ProphetStory(
      name: 'Zakariyya (AS)',
      arabicName: 'زكريا',
      title: 'The Guardian of Maryam',
      era: 'c. 1 BCE',
      color: Color(0xFF00897B),
      order: 19,
      sections: [
        StorySection(
          heading: 'The Righteous Priest',
          body: 'Zakariyya was a prophet and priest of Bani Israel. He was given the care of Maryam, the daughter of Imran, who was dedicated to serve in the temple. He marveled at her provision that came from Allah.',
        ),
        StorySection(
          heading: 'The Prayer for a Child',
          body: 'Despite being old and his wife being barren, Zakariyya prayed for a righteous heir to continue the prophetic mission. He prayed in secret, showing humility.',
        ),
        StorySection(
          heading: 'The Glad Tidings',
          body: 'Angels announced that Allah had accepted his prayer and would give him a son named Yahya — a name no one had borne before. Zakariyya asked for a sign. The sign was that he would not speak to people for three days.',
        ),
        StorySection(
          heading: 'His Legacy',
          body: 'Zakariyya\'s son Yahya became a prophet, the one who would confirm the truth and prepare the way for Isa (AS). Zakariyya lived to see his son grow in wisdom and devotion.',
        ),
      ],
      lessons: [
        'Never stop making dua, even when the situation seems impossible.',
        'Allah answers prayers in His own way and time.',
        'Serving the righteous (like Maryam) brings blessings.',
        'A righteous child is one of the greatest gifts.',
      ],
      quranReferences: [
        'Surah Maryam (19): 2-15',
        'Surah Al Imran (3): 35-41',
        'Surah Al-Anbiya (21): 89-90',
      ],
    ),
    ProphetStory(
      name: 'Yahya (AS)',
      arabicName: 'يحيى',
      title: 'The Forerunner',
      era: 'c. 1 BCE',
      color: Color(0xFF00695C),
      order: 20,
      sections: [
        StorySection(
          heading: 'The Miracle Birth',
          body: 'Yahya was born to Zakariyya and his barren wife in their old age. Allah gave him wisdom as a child. He was given the name Yahya, meaning "he who lives," as the Quran says Allah had not named anyone before him.',
        ),
        StorySection(
          heading: 'His Character',
          body: 'Yahya was gentle, devout, and chaste. He was kind to his parents. He spent his youth in worship and was given prophethood. He called Bani Israel to repent and prepare for the coming of Isa (AS).',
        ),
        StorySection(
          heading: 'His End',
          body: 'Yahya spoke truth to power, condemning the local ruler\'s unlawful marriage. This enraged the ruler\'s wife, who plotted against him. Through her scheming, Yahya was killed — his blood was the first unjust blood spilled in that era.',
        ),
      ],
      lessons: [
        'A righteous life is more valuable than a long life.',
        'Speaking truth to corrupt power is prophetic courage.',
        'Chastity and devotion in youth are honored by Allah.',
        'Sometimes the cost of truth is your life — pay it willingly.',
      ],
      quranReferences: [
        'Surah Maryam (19): 7-15',
        'Surah Al Imran (3): 38-41',
        'Surah Al-Anbiya (21): 90',
      ],
    ),
    ProphetStory(
      name: 'Isa (AS)',
      arabicName: 'عيسى',
      title: 'The Messiah — Spirit of Allah',
      era: 'c. 1 CE',
      color: Color(0xFF1565C0),
      order: 21,
      sections: [
        StorySection(
          heading: 'The Virgin Birth',
          body: 'Maryam, a devout servant of Allah, was visited by the angel Jibril. He gave her glad tidings of a pure son. She said: "How can I have a son when no man has touched me?" He said: "Thus Allah creates what He wills." Isa was born without a father.',
        ),
        StorySection(
          heading: 'The Miracles',
          body: 'Allah gave Isa remarkable miracles: speaking from the cradle, healing the blind and lepers, raising the dead by Allah\'s permission, making birds of clay come alive, and knowing what people ate and stored in their houses. Each miracle was by Allah\'s permission.',
        ),
        StorySection(
          heading: 'The Message',
          body: 'Isa confirmed the Torah and brought the Injil (Gospel). He called Bani Israel to worship Allah alone, to purify their hearts, and to care for the poor and marginalized. He simplified the law that had become burdened with excessive rulings.',
        ),
        StorySection(
          heading: 'The Disciples (Hawariyyun)',
          body: 'Isa chose twelve disciples who followed him devotedly. When Isa asked who would support him, they said: "We are the supporters of Allah." They were sincere and faithful companions.',
        ),
        StorySection(
          heading: 'The Plot and the Ascent',
          body: 'The leaders of Bani Israel plotted to kill Isa. Allah says they did not kill him nor crucify him, but it was made to appear so. Allah raised Isa to Himself. This is a core Islamic belief: Isa was not crucified; Allah saved and elevated him.',
        ),
        StorySection(
          heading: 'The Return',
          body: 'Islamic belief holds that Isa will return before the Day of Judgment as a sign of the Hour. He will break the cross, kill the Antichrist (Dajjal), and establish justice. He is alive with Allah, awaiting his return.',
        ),
      ],
      lessons: [
        'Allah can create anything without a cause — the virgin birth is proof.',
        'Miracles are from Allah, not the prophet himself.',
        'Worship is for Allah alone — Isa never claimed divinity.',
        'Sincere companions are the greatest asset of any mission.',
        'Allah protects His prophets from the plots of enemies.',
      ],
      quranReferences: [
        'Surah Al Imran (3): 45-59',
        'Surah Maryam (19): 16-36',
        'Surah Al-Ma\'idah (5): 110-120',
        'Surah An-Nisa (4): 157-158',
        'Surah As-Saff (61): 6',
      ],
    ),
    ProphetStory(
      name: 'Maryam (RA)',
      arabicName: 'مريم',
      title: 'The Greatest Woman — Mother of Isa',
      era: 'c. 1 BCE',
      color: Color(0xFFE91E63),
      order: 22,
      sections: [
        StorySection(
          heading: 'Dedicated to Allah',
          body: 'Maryam was the daughter of Imran and Hannah. Her mother dedicated her to serve in the temple before she was born. She was raised under the care of Zakariyya. Allah chose her above all women of her time.',
        ),
        StorySection(
          heading: 'Her Piety',
          body: 'Maryam was known for her devotion, chastity, and worship. She spent hours in the mihrab (prayer niche). Provision came to her from Allah — when Zakariyya entered, he found out-of-season fruits with her.',
        ),
        StorySection(
          heading: 'The Annunciation',
          body: 'The angel Jibril appeared to her as a well-proportioned man. She sought refuge in Allah. He told her he was a messenger from Allah to give her a righteous son. The conception was by Allah\'s command, a word and spirit from Him.',
        ),
        StorySection(
          heading: 'The Birth',
          body: 'Maryam withdrew alone for the birth. The pain drove her to a palm tree. She wished she had died and been forgotten. A voice called out from below: "Grieve not; your Lord has made a stream beneath you. Shake the trunk and fresh dates will fall." She returned with Isa.',
        ),
        StorySection(
          heading: 'The Accusation',
          body: 'Her people accused her of immorality. She remained silent as instructed, pointing to the baby. Isa spoke from the cradle: "I am a servant of Allah. He gave me the Book and made me a prophet." This silenced the accusers.',
        ),
      ],
      lessons: [
        'Maryam is the only woman mentioned by name in the Quran — her status is unique.',
        'Chastity and devotion are the greatest honors a person can have.',
        'Allah provides for His servants in miraculous ways.',
        'Patience through false accusations — truth speaks for itself.',
        'Women hold a special, elevated place in Islam when they devote themselves to Allah.',
      ],
      quranReferences: [
        'Surah Al Imran (3): 35-37, 42-47',
        'Surah Maryam (19): 16-34',
        'Surah At-Tahrim (66): 12',
        'Surah Al-Anbiya (21): 91',
      ],
    ),
    ProphetStory(
      name: 'Muhammad ﷺ',
      arabicName: 'محمد',
      title: 'The Final Messenger — Seal of the Prophets',
      era: '570-632 CE',
      color: Color(0xFF1B5E20),
      order: 23,
      sections: [
        StorySection(
          heading: 'Before Prophethood',
          body: 'Muhammad ﷺ was born in Makkah in 570 CE, into the tribe of Quraysh. His father died before his birth, and his mother died when he was six. He was raised by his grandfather Abdul-Muttalib and uncle Abu Talib. Known as "Al-Amin" (the trustworthy), he was respected for his honesty.',
        ),
        StorySection(
          heading: 'The First Revelation',
          body: 'At age 40, while meditating in the Cave of Hira, the angel Jibril appeared and commanded: "Read!" He said: "I cannot read." Three times it happened, then the first verses of Surah Al-Alaq were revealed: "Read in the name of your Lord who created..." The prophethood began.',
        ),
        StorySection(
          heading: 'Makkah Period',
          body: 'For 13 years, the Prophet ﷺ called Makkah to worship Allah alone. He faced persecution, boycott, torture of his followers, and the death of his beloved wife Khadijah and uncle Abu Talib. He never compromised the message.',
        ),
        StorySection(
          heading: 'The Hijrah',
          body: 'In 622 CE, the Prophet ﷺ migrated from Makkah to Madinah. This event marks the beginning of the Islamic calendar. In Madinah, he established a community based on faith, brotherhood, and justice — uniting the Muhajirun (emigrants) and Ansar (helpers).',
        ),
        StorySection(
          heading: 'The Battles',
          body: 'The Muslims faced attacks from Quraysh. Key battles: Badr (313 Muslims defeated 1000 Quraysh), Uhud (setback but taught discipline), Khandaq (the trench — defensive strategy won without major combat), and the conquest of Makkah (peaceful, 10,000 Muslims entered, and the Prophet ﷺ forgave his enemies).',
        ),
        StorySection(
          heading: 'The Farewell Sermon',
          body: 'In 632 CE, the Prophet ﷺ gave his Farewell Sermon on the plains of Arafat to over 100,000 pilgrims. He summarized the core of Islam: sanctity of life and property, women\'s rights, racial equality ("an Arab has no superiority over a non-Arab except by piety"), debt obligations, and holding fast to the Quran and Sunnah.',
        ),
        StorySection(
          heading: 'His Death',
          body: 'Shortly after the Farewell Pilgrimage, the Prophet ﷺ fell ill and passed away in Madinah at age 63, in the home of his wife Aisha. He was buried there. His final words were about prayer and what his right hand possessed. The revelation of the Quran was complete.',
        ),
      ],
      lessons: [
        'Honesty and trustworthiness are the foundation of character.',
        'Never compromise the truth, even under severe persecution.',
        'Forgiveness of enemies is the highest strength.',
        'Racial equality is not modern — it was established 1400 years ago.',
        'Hold fast to the Quran and Sunnah — this is the Prophet\'s final advice.',
        'Every action should begin with "Bismillah" — in the name of Allah.',
      ],
      quranReferences: [
        'Surah Al-Ahzab (33): 40 (Seal of Prophets)',
        'Surah Al-Alaq (96): 1-5 (First revelation)',
        'Surah Al-Fath (48): 1-3 (Conquest)',
        'Surah An-Nasr (110): 1-3 (Victory)',
        'Surah Al-Ma\'idah (5): 3 (Religion completed)',
      ],
    ),
  ];

  List<ProphetStory> getAllStories() {
    return _stories;
  }

  ProphetStory? getStoryByName(String name) {
    try {
      return _stories.firstWhere(
          (s) => s.name.toLowerCase().contains(name.toLowerCase()));
    } catch (_) {
      return null;
    }
  }
}
