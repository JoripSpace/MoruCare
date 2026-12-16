INSERT OR IGNORE INTO boards(slug,name,description,default_sort,created_at,updated_at) SELECT 'questions',name,description,default_sort,created_at,unixepoch()*1000 FROM boards WHERE slug='faq';
UPDATE posts SET board='questions',slug=replace(slug,'faq-','questions-'),updated_at=unixepoch()*1000 WHERE board='faq' AND slug LIKE 'faq-%';
DELETE FROM boards WHERE slug='faq' AND NOT EXISTS(SELECT 1 FROM posts WHERE board='faq');
