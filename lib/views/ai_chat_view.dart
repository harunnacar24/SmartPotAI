import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/ai_chat_viewmodel.dart';

class AiChatView extends StatefulWidget {
  final int plantId;
  final String plantName;

  const AiChatView({super.key, required this.plantId, required this.plantName});

  @override
  State<AiChatView> createState() => _AiChatViewState();
}

class _AiChatViewState extends State<AiChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AiChatViewModel(),
      child: Consumer<AiChatViewModel>(
        builder: (context, vm, _) {
          if (!vm.isLoading) _scrollToBottom();
          return Scaffold(
            backgroundColor: const Color(0xFFF5F5F5),
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("AI Bitki Asistanı",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(widget.plantName,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context)),
            ),
            body: Column(
              children: [
                Expanded(
                  child: vm.bosEkran
                      ? _buildBosEkran()
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: vm.mesajlar.length + (vm.isLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == vm.mesajlar.length) return _buildYaziyorBalonu();
                            final mesaj = vm.mesajlar[index];
                            return _buildMesajBalonu(mesaj['text']!, mesaj['role'] == 'user');
                          },
                        ),
                ),
                if (vm.oneriGoster) _buildOneriSatiri(vm),
                _buildMesajAlani(vm),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBosEkran() => Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                  radius: 45,
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.eco, color: Color(0xFF2E7D32), size: 50)),
              const SizedBox(height: 20),
              const Text("Bitki Asistanın",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("${widget.plantName} hakkında her şeyi sorabilirsin.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );

  Widget _buildOneriSatiri(AiChatViewModel vm) => Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: vm.oneriler.map((oneri) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => vm.soruGonder(widget.plantId, oneri),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFC8E6C9)),
                  ),
                  child: Text(oneri,
                      style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 13)),
                ),
              ),
            )).toList(),
          ),
        ),
      );

  Widget _buildMesajBalonu(String metin, bool kullanici) => Align(
        alignment: kullanici ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: kullanici ? const Color(0xFF2E7D32) : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(kullanici ? 18 : 4),
              bottomRight: Radius.circular(kullanici ? 4 : 18),
            ),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
          ),
          child: Text(metin,
              style: TextStyle(
                  color: kullanici ? Colors.white : Colors.black87,
                  fontSize: 15,
                  height: 1.4)),
        ),
      );

  Widget _buildYaziyorBalonu() => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [_buildNokta(0), const SizedBox(width: 4), _buildNokta(150), const SizedBox(width: 4), _buildNokta(300)],
          ),
        ),
      );

  Widget _buildNokta(int delayMs) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.4, end: 1.0),
        duration: Duration(milliseconds: 600 + delayMs),
        builder: (_, val, __) => Opacity(
          opacity: val,
          child: const CircleAvatar(radius: 4, backgroundColor: Color(0xFF2E7D32)),
        ),
      );

  Widget _buildMesajAlani(AiChatViewModel vm) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (s) {
                  vm.soruGonder(widget.plantId, s);
                  _controller.clear();
                },
                decoration: InputDecoration(
                  hintText: "Bitkini sor...",
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                vm.soruGonder(widget.plantId, _controller.text);
                _controller.clear();
              },
              child: CircleAvatar(
                radius: 24,
                backgroundColor: vm.isLoading ? Colors.grey : const Color(0xFF2E7D32),
                child: vm.isLoading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      );
}
