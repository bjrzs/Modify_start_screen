import 'package:flutter/material.dart';

/// 分组标题栏组件：显示分组名称，支持编辑和删除
class FenZu_BiaoTi extends StatefulWidget {
  final String mingCheng; // 分组名称
  final int ciTie_ShuLiang; // 该分组内磁贴数量
  final ValueChanged<String>? xiuGai_MingCheng; // 修改名称回调
  final VoidCallback? shanChu_FenZu; // 删除分组回调
  final VoidCallback? shangYi; // 上移分组
  final VoidCallback? xiaYi; // 下移分组

  const FenZu_BiaoTi({
    super.key,
    required this.mingCheng,
    this.ciTie_ShuLiang = 0,
    this.xiuGai_MingCheng,
    this.shanChu_FenZu,
    this.shangYi,
    this.xiaYi,
  });

  @override
  State<FenZu_BiaoTi> createState() => _FenZu_BiaoTi_ZhuangTai();
}

class _FenZu_BiaoTi_ZhuangTai extends State<FenZu_BiaoTi> {
  bool _zhengZai_BianJi = false;
  late TextEditingController _bianJi_KongZhi;

  @override
  void initState() {
    super.initState();
    _bianJi_KongZhi = TextEditingController(text: widget.mingCheng);
  }

  @override
  void didUpdateWidget(FenZu_BiaoTi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mingCheng != widget.mingCheng && !_zhengZai_BianJi) {
      _bianJi_KongZhi.text = widget.mingCheng;
    }
  }

  @override
  void dispose() {
    _bianJi_KongZhi.dispose();
    super.dispose();
  }

  void _queRen_BianJi() {
    setState(() => _zhengZai_BianJi = false);
    final xinMingCheng = _bianJi_KongZhi.text.trim();
    if (xinMingCheng.isNotEmpty && xinMingCheng != widget.mingCheng) {
      widget.xiuGai_MingCheng?.call(xinMingCheng);
    } else {
      _bianJi_KongZhi.text = widget.mingCheng;
    }
  }

  @override
  Widget build(BuildContext context) {
    final zhuti = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, top: 16, bottom: 6),
      child: Row(
        children: [
          // 分组名称（可编辑）
          Expanded(
            child: _zhengZai_BianJi
                ? SizedBox(
                    height: 32,
                    child: TextField(
                      controller: _bianJi_KongZhi,
                      autofocus: true,
                      style: zhuti.textTheme.titleSmall?.copyWith(
                        color: zhuti.colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      onSubmitted: (_) => _queRen_BianJi(),
                    ),
                  )
                : GestureDetector(
                    onDoubleTap: () => setState(() => _zhengZai_BianJi = true),
                    child: Row(
                      children: [
                        Text(
                          widget.mingCheng.isEmpty ? '未命名分组' : widget.mingCheng,
                          style: zhuti.textTheme.titleSmall?.copyWith(
                            color: zhuti.colorScheme.onSurface.withValues(alpha: 0.85),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${widget.ciTie_ShuLiang})',
                          style: zhuti.textTheme.bodySmall?.copyWith(
                            color: zhuti.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // 操作按钮
          if (_zhengZai_BianJi) ...[
            IconButton(
              icon: const Icon(Icons.check, size: 18),
              onPressed: _queRen_BianJi,
              tooltip: '确认',
              iconSize: 18,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () {
                setState(() => _zhengZai_BianJi = false);
                _bianJi_KongZhi.text = widget.mingCheng;
              },
              tooltip: '取消',
              iconSize: 18,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.edit, size: 16),
              onPressed: () => setState(() => _zhengZai_BianJi = true),
              tooltip: '重命名',
              iconSize: 16,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
            ),
            IconButton(
              icon: const Icon(Icons.arrow_upward, size: 16),
              onPressed: widget.shangYi,
              tooltip: '上移',
              iconSize: 16,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
            ),
            IconButton(
              icon: const Icon(Icons.arrow_downward, size: 16),
              onPressed: widget.xiaYi,
              tooltip: '下移',
              iconSize: 16,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 16, color: Colors.redAccent),
              onPressed: widget.shanChu_FenZu,
              tooltip: '删除分组',
              iconSize: 16,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
            ),
          ],
        ],
      ),
    );
  }
}
