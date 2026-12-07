import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/area_model.dart';
import '../models/order_model.dart';
import '../models/rate_model.dart';
import '../providers/logistik_provider.dart';

class LogistikPage extends StatefulWidget {
  const LogistikPage({super.key});

  @override
  State<LogistikPage> createState() => _LogistikPageState();
}

class _LogistikPageState extends State<LogistikPage> {
  final TextEditingController _weightController = TextEditingController(
    text: '1000',
  );

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Logistik & Cek Tarif Kurir',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Form',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<LogistikProvider>().resetAll();
              _weightController.text = '1000';
            },
          ),
        ],
      ),
      body: Consumer<LogistikProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRouteCard(context, provider),
                const SizedBox(height: 16),
                _buildWeightAndSubmit(context, provider),
                const SizedBox(height: 24),
                _buildRatesSection(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRouteCard(BuildContext context, LogistikProvider provider) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.route, color: Colors.indigo),
                SizedBox(width: 8),
                Text(
                  'Rute Pengiriman (GET Areas)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildAreaTile(
              context: context,
              label: 'Kecamatan / Kota Asal',
              icon: Icons.trip_origin,
              iconColor: Colors.blue,
              selectedArea: provider.originArea,
              onSelect: provider.setOriginArea,
            ),
            const SizedBox(height: 12),
            _buildAreaTile(
              context: context,
              label: 'Kecamatan / Kota Tujuan',
              icon: Icons.location_on,
              iconColor: Colors.red,
              selectedArea: provider.destinationArea,
              onSelect: provider.setDestinationArea,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAreaTile({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color iconColor,
    required AreaModel? selectedArea,
    required ValueChanged<AreaModel> onSelect,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openAreaSearchModal(
        context: context,
        title: 'Cari $label',
        onSelected: onSelect,
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selectedArea?.name ?? 'Ketuk untuk mencari wilayah...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selectedArea != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: selectedArea != null ? null : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.search),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightAndSubmit(
    BuildContext context,
    LogistikProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Berat Paket (gram)',
            hintText: 'Contoh: 1000 untuk 1 kg',
            prefixIcon: const Icon(Icons.scale),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (val) {
            provider.setWeight(int.tryParse(val) ?? 1000);
          },
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: provider.isLoadingRates
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    final error = await provider.checkShippingRates();
                    if (!context.mounted) return;
                    if (error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(error),
                          backgroundColor: Colors.red.shade700,
                        ),
                      );
                    }
                  },
            icon: provider.isLoadingRates
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.local_shipping),
            label: Text(
              provider.isLoadingRates
                  ? 'Menghitung Tarif...'
                  : 'Cek Tarif Kurir (POST)',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRatesSection(BuildContext context, LogistikProvider provider) {
    if (provider.rates.isEmpty && provider.selectedCourierFilter == 'Semua') {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilihan Layanan Kurir',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: provider.availableCourierNames.map((courier) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(courier),
                  selected: provider.selectedCourierFilter == courier,
                  onSelected: (_) => provider.setCourierFilter(courier),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.rates.length,
          itemBuilder: (context, index) {
            final rate = provider.rates[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.indigo.shade50,
                      child: Text(
                        rate.courierCode.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo.shade800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${rate.courierName} - ${rate.serviceName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Estimasi: ${rate.duration}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            rate.formattedPrice,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _openCreateOrderModal(context, rate),
                      child: const Text('Buat Resi'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // Modal Pencarian Wilayah (Memanggil GET /v1/maps/areas)
  void _openAreaSearchModal({
    required BuildContext context,
    required String title,
    required ValueChanged<AreaModel> onSelected,
  }) {
    final provider = context.read<LogistikProvider>();
    final searchCtrl = TextEditingController();
    List<AreaModel> results = [];
    bool isSearching = false;
    String? errorText;
    Timer? debounce;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            void onQueryChanged(String query) {
              debounce?.cancel();
              if (query.trim().length < 3) {
                setModalState(() {
                  results = [];
                  errorText = null;
                });
                return;
              }
              debounce = Timer(const Duration(milliseconds: 450), () async {
                setModalState(() {
                  isSearching = true;
                  errorText = null;
                });
                try {
                  final data = await provider.searchAreas(query);
                  if (!ctx.mounted) return;
                  setModalState(() {
                    results = data;
                    isSearching = false;
                  });
                } catch (e) {
                  if (!ctx.mounted) return;
                  setModalState(() {
                    errorText = e.toString().replaceFirst('Exception: ', '');
                    isSearching = false;
                  });
                }
              });
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: SizedBox(
                height: 440,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: searchCtrl,
                      autofocus: true,
                      onChanged: onQueryChanged,
                      decoration: InputDecoration(
                        hintText: 'Ketik minimal 3 huruf (misal: Gubeng, Malang)...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (isSearching)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (errorText != null)
                      Expanded(
                        child: Center(
                          child: Text(
                            errorText!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else if (results.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Ketik nama kecamatan, kota, atau kode pos',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          itemCount: results.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final area = results[i];
                            return ListTile(
                              leading: const Icon(Icons.place_outlined),
                              title: Text(
                                area.shortTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${area.province} • Kode Pos ${area.postalCode}',
                              ),
                              onTap: () {
                                debounce?.cancel();
                                onSelected(area);
                                Navigator.pop(sheetCtx);
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Modal Form Order (Memanggil POST /v1/orders untuk membuat Resi)
  void _openCreateOrderModal(BuildContext context, CourierRateModel rate) {
    final formKey = GlobalKey<FormState>();
    final senderNameCtrl = TextEditingController(text: 'Pengirim Contoh');
    final senderPhoneCtrl = TextEditingController(text: '081234567890');
    final senderAddrCtrl = TextEditingController(text: 'Jl. Merdeka No. 10');
    final receiverNameCtrl = TextEditingController(text: 'Penerima Contoh');
    final receiverPhoneCtrl = TextEditingController(text: '089876543210');
    final receiverAddrCtrl = TextEditingController(text: 'Jl. Sudirman No. 25');
    final itemNameCtrl = TextEditingController(text: 'Paket Elektronik');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Buat Order Pengiriman (POST Order)',
                    style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '${rate.courierName} - ${rate.serviceName} (${rate.formattedPrice})',
                    style: TextStyle(color: Colors.indigo.shade700, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: itemNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Barang',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: senderNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nama Pengirim',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: senderPhoneCtrl,
                          decoration: const InputDecoration(
                            labelText: 'HP Pengirim',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: senderAddrCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Lengkap Pengirim',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: receiverNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nama Penerima',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: receiverPhoneCtrl,
                          decoration: const InputDecoration(
                            labelText: 'HP Penerima',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: receiverAddrCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Lengkap Penerima',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  Consumer<LogistikProvider>(
                    builder: (_, provider, __) {
                      return SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: provider.isCreatingOrder
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  try {
                                    final order = await provider.submitOrder(
                                      rate: rate,
                                      senderName: senderNameCtrl.text,
                                      senderPhone: senderPhoneCtrl.text,
                                      senderAddress: senderAddrCtrl.text,
                                      receiverName: receiverNameCtrl.text,
                                      receiverPhone: receiverPhoneCtrl.text,
                                      receiverAddress: receiverAddrCtrl.text,
                                      itemName: itemNameCtrl.text,
                                    );
                                    if (!sheetCtx.mounted) return;
                                    Navigator.pop(sheetCtx);
                                    _showOrderSuccessDialog(order);
                                  } catch (e) {
                                    if (!sheetCtx.mounted) return;
                                    ScaffoldMessenger.of(sheetCtx).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst(
                                                'Exception: ',
                                                '',
                                              ),
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                          icon: provider.isCreatingOrder
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send),
                          label: Text(
                            provider.isCreatingOrder
                                ? 'Mengirim Order...'
                                : 'Kirim & Generate Resi',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showOrderSuccessDialog(OrderResponseModel order) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Order Berhasil Dibuat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order ID: ${order.orderId}'),
            const SizedBox(height: 6),
            Text('Kurir: ${order.courierCompany} (${order.courierType})'),
            const SizedBox(height: 6),
            Text('Status: ${order.status}'),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                'No. Resi: ${order.waybillId}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade900,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: order.waybillId));
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nomor resi disalin')),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Salin Resi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}