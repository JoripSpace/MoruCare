-- 모루케어 홈 화면 보강: 서비스별 포함 작업, 이용 요금, 방문 전 준비 사항, 자주 묻는 질문, 뉴스 글
-- 요금은 템플릿 기본값이며 관리자 화면의 게시판(이용 요금)에서 수정할 수 있다.

-- 서비스 게시판: 포함 작업 목록(한 줄에 한 항목)
INSERT OR IGNORE INTO board_fields(id,board_slug,field_key,field_label,field_type,description,placeholder,sort_order,created_at,updated_at)
VALUES('moru-service-checklist','service','checklist','포함 작업','textarea','홈 화면 서비스 소개에 체크 항목으로 표시됩니다. 한 줄에 한 항목씩 입력하세요.','',0,unixepoch()*1000,unixepoch()*1000);

INSERT OR IGNORE INTO post_field_values(post_id,field_id,value_text,updated_at)
SELECT id,'moru-service-checklist',
 CASE slug
  WHEN 'service-0' THEN '가스레인지·인덕션 상판 기름때 제거
조리대와 상부장 문 닦기
싱크볼·배수구 물때 제거
수전 물 자국 제거
주방 바닥 마무리 닦기'
  WHEN 'service-1' THEN '세면대·수전 물때 제거
거울과 샤워부스 유리 얼룩 제거
변기 안팎 세척
바닥 타일·줄눈 물때 제거
배수구 머리카락 정리'
  ELSE '주방·욕실 청소 포함
거실과 방 바닥 진공 후 물걸레
창틀·문틀 먼지 제거
가구 위 먼지 닦기
쓰레기 분리 정리'
 END,unixepoch()*1000
FROM posts WHERE board='service' AND slug IN ('service-0','service-1','service-2') AND deleted_at IS NULL;

-- 이용 요금 게시판
INSERT OR IGNORE INTO boards(slug,name,description,default_sort,created_at,updated_at)
VALUES('pricing','이용 요금','홈 화면 이용 요금 안내. 분류는 기본 요금 또는 추가 옵션으로 입력합니다.','display_asc',unixepoch()*1000,unixepoch()*1000);
INSERT OR IGNORE INTO board_fields(id,board_slug,field_key,field_label,field_type,description,placeholder,sort_order,created_at,updated_at)
VALUES('moru-pricing-price','pricing','price','요금','text','홈 화면에 표시할 금액입니다.','69,000원부터',0,unixepoch()*1000,unixepoch()*1000);

INSERT OR IGNORE INTO posts(board,slug,category,title,excerpt,body,display_order,status,published,created_at,updated_at) VALUES
('pricing','pricing-0','기본 요금','주방','조리대·가스레인지·싱크대 기본 청소','<p>조리대·가스레인지·싱크대 기본 청소</p>',0,'published',1,unixepoch()*1000,unixepoch()*1000),
('pricing','pricing-1','기본 요금','욕실 1곳','세면대·변기·거울·바닥 기본 청소','<p>세면대·변기·거울·바닥 기본 청소</p>',1,'published',1,unixepoch()*1000,unixepoch()*1000),
('pricing','pricing-2','기본 요금','집 전체 · 전용 59㎡ 이하','주방, 욕실 1곳, 거실과 방 바닥','<p>주방, 욕실 1곳, 거실과 방 바닥</p>',2,'published',1,unixepoch()*1000,unixepoch()*1000),
('pricing','pricing-3','기본 요금','집 전체 · 전용 84㎡ 이하','주방, 욕실 2곳, 거실과 방 바닥','<p>주방, 욕실 2곳, 거실과 방 바닥</p>',3,'published',1,unixepoch()*1000,unixepoch()*1000),
('pricing','pricing-4','추가 옵션','냉장고 내부','선반을 꺼내 세척하고 내부를 닦습니다.','<p>선반을 꺼내 세척하고 내부를 닦습니다.</p>',4,'published',1,unixepoch()*1000,unixepoch()*1000),
('pricing','pricing-5','추가 옵션','오븐·전자레인지 내부','내부 기름때와 음식 자국을 제거합니다.','<p>내부 기름때와 음식 자국을 제거합니다.</p>',5,'published',1,unixepoch()*1000,unixepoch()*1000),
('pricing','pricing-6','추가 옵션','베란다·창틀','베란다 바닥과 창틀 먼지를 닦습니다.','<p>베란다 바닥과 창틀 먼지를 닦습니다.</p>',6,'published',1,unixepoch()*1000,unixepoch()*1000),
('pricing','pricing-7','추가 옵션','욕실 추가 1곳','집 전체 청소에 욕실을 한 곳 더합니다.','<p>집 전체 청소에 욕실을 한 곳 더합니다.</p>',7,'published',1,unixepoch()*1000,unixepoch()*1000);

INSERT OR IGNORE INTO post_field_values(post_id,field_id,value_text,updated_at)
SELECT id,'moru-pricing-price',
 CASE slug
  WHEN 'pricing-0' THEN '69,000원부터'
  WHEN 'pricing-1' THEN '49,000원부터'
  WHEN 'pricing-2' THEN '149,000원부터'
  WHEN 'pricing-3' THEN '189,000원부터'
  WHEN 'pricing-4' THEN '+30,000원'
  WHEN 'pricing-5' THEN '+20,000원'
  WHEN 'pricing-6' THEN '+30,000원'
  ELSE '+40,000원'
 END,unixepoch()*1000
FROM posts WHERE board='pricing' AND slug LIKE 'pricing-%' AND deleted_at IS NULL;

-- 방문 전 준비 사항 게시판
INSERT OR IGNORE INTO boards(slug,name,description,default_sort,created_at,updated_at)
VALUES('prepare','방문 전 준비 사항','홈 화면 방문 전 준비 사항 목록입니다.','display_asc',unixepoch()*1000,unixepoch()*1000);
INSERT OR IGNORE INTO posts(board,slug,category,title,excerpt,body,display_order,status,published,created_at,updated_at) VALUES
('prepare','prepare-0','01','귀중품 따로 보관','현금, 보석, 중요 서류는 방문 전에 서랍이나 금고에 따로 넣어 주세요.','<p>현금, 보석, 중요 서류는 방문 전에 서랍이나 금고에 따로 넣어 주세요.</p>',0,'published',1,unixepoch()*1000,unixepoch()*1000),
('prepare','prepare-1','02','주의할 소재 알려 주기','대리석, 원목, 코팅 가구처럼 세제에 약한 소재가 있으면 문의할 때 알려 주세요.','<p>대리석, 원목, 코팅 가구처럼 세제에 약한 소재가 있으면 문의할 때 알려 주세요.</p>',1,'published',1,unixepoch()*1000,unixepoch()*1000),
('prepare','prepare-2','03','출입 방법 확인','공동현관 출입 방법과 주차 가능 여부를 방문 전날까지 알려 주세요.','<p>공동현관 출입 방법과 주차 가능 여부를 방문 전날까지 알려 주세요.</p>',2,'published',1,unixepoch()*1000,unixepoch()*1000),
('prepare','prepare-3','04','반려동물 공간 정하기','반려동물이 있다면 작업하는 동안 머무를 방을 정해 주세요.','<p>반려동물이 있다면 작업하는 동안 머무를 방을 정해 주세요.</p>',3,'published',1,unixepoch()*1000,unixepoch()*1000);

-- 자주 묻는 질문 게시판 (제목=질문, 요약=답변)
INSERT OR IGNORE INTO boards(slug,name,description,default_sort,created_at,updated_at)
VALUES('faq','자주 묻는 질문','제목에 질문을, 요약에 답변을 입력합니다.','display_asc',unixepoch()*1000,unixepoch()*1000);
INSERT OR IGNORE INTO posts(board,slug,category,title,excerpt,body,display_order,status,published,created_at,updated_at) VALUES
('faq','faq-0','이용','청소 도구와 세제를 따로 준비해야 하나요?','기본 청소 도구와 세제는 직원이 가져갑니다. 쓰지 않았으면 하는 세제가 있다면 문의할 때 알려 주세요.','<p>기본 청소 도구와 세제는 직원이 가져갑니다. 쓰지 않았으면 하는 세제가 있다면 문의할 때 알려 주세요.</p>',0,'published',1,unixepoch()*1000,unixepoch()*1000),
('faq','faq-1','이용','한 공간만 맡겨도 되나요?','네. 주방이나 욕실 한 곳만 골라 신청할 수 있고, 필요한 옵션만 더할 수 있습니다.','<p>네. 주방이나 욕실 한 곳만 골라 신청할 수 있고, 필요한 옵션만 더할 수 있습니다.</p>',1,'published',1,unixepoch()*1000,unixepoch()*1000),
('faq','faq-2','이용','집에 없어도 청소를 받을 수 있나요?','출입 방법을 미리 알려 주시면 부재 중에도 진행하고, 작업 후 체크리스트로 마무리 상태를 안내합니다.','<p>출입 방법을 미리 알려 주시면 부재 중에도 진행하고, 작업 후 체크리스트로 마무리 상태를 안내합니다.</p>',2,'published',1,unixepoch()*1000,unixepoch()*1000),
('faq','faq-3','일정','청소 시간은 얼마나 걸리나요?','공간 크기와 오염 정도에 따라 달라집니다. 일정을 조율할 때 예상 작업 시간을 함께 안내합니다.','<p>공간 크기와 오염 정도에 따라 달라집니다. 일정을 조율할 때 예상 작업 시간을 함께 안내합니다.</p>',3,'published',1,unixepoch()*1000,unixepoch()*1000),
('faq','faq-4','요금','최종 금액은 어떻게 정해지나요?','문의 양식에 공간과 원하는 날짜를 남겨 주시면, 공간 크기와 오염 정도를 확인한 뒤 방문 전에 최종 금액을 안내합니다.','<p>문의 양식에 공간과 원하는 날짜를 남겨 주시면, 공간 크기와 오염 정도를 확인한 뒤 방문 전에 최종 금액을 안내합니다.</p>',4,'published',1,unixepoch()*1000,unixepoch()*1000);

-- 뉴스룸 글 추가
INSERT OR IGNORE INTO posts(board,slug,category,title,excerpt,body,display_order,status,published,created_at,updated_at) VALUES
('news','news-1','생활 팁','샤워 후 1분, 욕실 물때를 줄이는 습관','샤워를 마친 뒤 벽과 유리의 물기를 스퀴지로 걷어 내면 물때가 쌓이는 속도가 느려집니다.','<p>욕실 물때는 물방울이 마르면서 남은 무기질이 겹겹이 쌓여 생깁니다. 샤워를 마친 직후 유리와 벽 타일의 물기를 스퀴지로 위에서 아래로 걷어 내면 얼룩이 생길 틈이 줄어듭니다.</p><p>환기는 샤워 후 30분 이상 유지하고, 배수구 거름망의 머리카락은 그때그때 비워 주세요. 이미 굳은 물때는 정기 방문 청소 때 함께 정리해 드립니다.</p>',1,'published',1,unixepoch()*1000,unixepoch()*1000),
('news','news-2','생활 팁','기름때는 굳기 전에 닦으면 쉽게 지워집니다','조리를 마치고 상판이 식은 직후 젖은 행주로 닦으면 세제 없이도 대부분 지워집니다.','<p>기름은 식으면서 먼지와 엉겨 단단해집니다. 조리를 마치고 상판이 충분히 식은 직후, 따뜻한 물에 적신 행주로 한 번 닦아 두면 세제 없이도 대부분 지워집니다.</p><p>후드 필터와 가스레인지 주변처럼 오래 쌓인 기름때는 주방 청소를 신청할 때 함께 알려 주세요.</p>',2,'published',1,unixepoch()*1000,unixepoch()*1000);
