# Rắn săn mồi viết bằng Blood

Game console cho Windows 10/11 (x86-64), viết bằng [Blood](https://github.com/anomalyco/blood) 0.0.26.
Blood còn ở giai đoạn pre-alpha nên cú pháp có thể đổi ở bản sau.

## Cách chơi

Chạy `snake.exe`. Cửa sổ cần tối thiểu 62x22 ký tự.

| Phím | Tác dụng |
|---|---|
| Mũi tên hoặc W A S D | Đổi hướng |
| P hoặc Space | Tạm dừng / tiếp tục |
| R | Chơi lại |
| Q, Esc hoặc Ctrl+C | Thoát |

Mỗi mồi được 10 điểm, rắn dài thêm một ô và chạy nhanh hơn. Đâm vào tường hoặc thân là thua.

## Mã nguồn

| File | Nội dung |
|---|---|
| `game.blood` | Luật chơi, không phụ thuộc màn hình hay đồng hồ |
| `view.blood` | Vẽ một khung hình vào mảng ô ký tự |
| `console.blood` | Gọi API console của Windows (`kernel32`) |
| `main.blood` | Phím bấm và vòng lặp game |
| `game_tests.blood` | Test |
| `windows/winstart.c` | Mã khởi động, chỉ dùng khi build chéo từ Linux |

## Build

Chạy test:

```sh
blood test
```

Trên Linux (cách đã dùng để tạo file `.exe`):

```sh
./build-windows.sh
```

Trên Windows: cài Blood theo
[hướng dẫn cho Windows](https://github.com/anomalyco/blood/blob/HEAD/docs/windows-bootstrap.md)
(cần Clang, `lld-link`, MSVC Build Tools và Windows SDK), rồi chạy `blood build -o snake.exe`.
Cách này chưa được thử.
