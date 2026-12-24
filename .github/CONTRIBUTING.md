# Contributing

## Workflow
Issue -> Branch -> Code + Commit -> Pull Request -> Review -> Merge

1. Mọi công việc bắt đầu từ một Issue có Description và Acceptance Criteria.
2. Tạo nhánh từ `main` đã cập nhật: `git switch main`, `git pull --ff-only origin main`, `git switch -c <type>/<mô-tả-ngắn>`.
3. Không push thẳng lên `main`.

## Branch names
`<type>/<short-description>`, ví dụ `feature/search-project`, `fix/navbar-mobile`, `docs/readme`, `chore/ci`.
Tránh `test`, `update1`, `abc`.

## Commits
Conventional Commits: `feat: ...`, `fix: ...`, `docs: ...`, `refactor: ...`, `chore: ...`. Mỗi commit một ý.

## Pull requests
- Điền đủ Summary, Changes, Screenshot (nếu có UI), Related Issue (`Fixes #N`), Testing.
- PR nhắm vào `main`. Ít nhất 1 người khác review; không tự approve PR của mình.

## Review
Đọc Files changed, không chỉ đọc mô tả. Nhận xét cụ thể, có lý do, có đề xuất. Review code, không phán xét người.
Chọn Comment, Request changes hoặc Approve đúng tình huống.

## Labels
`feature`, `bug`, `enhancement`, `documentation`, `chore`; ưu tiên `priority/high`, `priority/low`.

## Definition of Done
- [ ] Hoạt động đúng Acceptance Criteria
- [ ] Commit rõ ràng, không có file thừa hoặc bí mật
- [ ] Có Pull Request liên kết Issue
- [ ] Đã review và xử lý góp ý
- [ ] Đã merge theo quy định của nhóm
