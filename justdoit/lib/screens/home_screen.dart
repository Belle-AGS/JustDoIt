import 'package:flutter/material.dart';

import '../services/storage_helper.dart';
import '../team_crud_template.dart';
import 'cart_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.profileName});
  final String profileName;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final _storage = StorageHelper(profileName: widget.profileName);
  final _search = TextEditingController();
  List<Competition> _items = [];
  String _category = 'All';
  int _tab = 0;
  bool _busy = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _busy = true);
    try {
      final saved = await _storage.readCustomItems();
      if (!mounted) return;
      setState(() {
        _items = saved;
        _loadFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectTab(int value) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = value);
  }

  Future<void> _change({
    required Future<void> Function() write,
    required String success,
    bool openList = false,
  }) async {
    if (_busy || _loadFailed) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    try {
      await write();
      final saved = await _storage.readCustomItems();
      if (!mounted) return;
      setState(() {
        _items = saved;
        if (openList) _tab = 1;
      });
      _message(success);
    } catch (_) {
      // A read can fail even after a successful write. Reload before any retry.
      if (mounted) {
        setState(() => _loadFailed = true);
        _message(
            'Could not refresh your saved list. Tap Retry to load it again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _register(Competition item) async {
    if (_items.any((saved) => saved.id == item.id)) {
      _selectTab(1);
      return;
    }
    await _change(
      write: () => _storage.createCustomItem(item),
      success: '${item.name} added to your list.',
      openList: true,
    );
  }

  Future<void> _edit([Competition? item]) async {
    final edited = await Navigator.of(context).push<Competition>(
      MaterialPageRoute(builder: (_) => _CompetitionEditor(item: item)),
    );
    if (edited == null || !mounted) return;
    await _change(
      write: () => item == null
          ? _storage.createCustomItem(edited)
          : _storage.updateCustomItem(edited),
      success:
          item == null ? 'Competition added to your list.' : 'Changes saved.',
      openList: true,
    );
  }

  Future<void> _delete(Competition item) => _change(
        write: () => _storage.deleteCustomItem(item.id),
        success: '${item.name} removed from your list.',
      );

  Future<void> _checkout() async {
    if (_busy || _items.isEmpty) return;
    final count = _items.length;
    final total = _items.fold(0, (sum, item) => sum + item.price);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Confirm checkout'),
        content: Text(
            'Register for $count ${count == 1 ? itemNoun : "${itemNoun}s"} for ${formatRupiah(total)}? This demo clears your list without charging you.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _change(
      write: _storage.clearCustomItems,
      success:
          'Demo checkout complete for $count ${count == 1 ? 'registration' : 'registrations'}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final available = !_busy && !_loadFailed;
    final cart = Badge(
      isLabelVisible: _items.isNotEmpty,
      label: Text('${_items.length}'),
      child: const Icon(Icons.shopping_bag_outlined),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? appTitle : 'Shopping cart'),
        actions: [
          if (_tab == 0)
            IconButton(
              tooltip: 'Open cart',
              onPressed: () => _selectTab(1),
              icon: cart,
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: _loadFailed
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Your saved list could not be loaded.'),
                    TextButton(
                        onPressed: _busy ? null : _load,
                        child: const Text('Retry')),
                  ]),
                ),
              )
            : _tab == 0
                ? _explore(available)
                : CartScreen(
                    items: _items,
                    busy: _busy,
                    onAdd: _edit,
                    onEdit: _edit,
                    onDelete: _delete,
                    onCheckout: _checkout,
                  ),
      ),
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: _selectTab,
              destinations: [
                const NavigationDestination(
                    icon: Icon(Icons.explore_outlined), label: 'Explore'),
                NavigationDestination(icon: cart, label: 'My list'),
              ],
            ),
    );
  }

  Widget _explore(bool available) {
    final query = _search.text.trim().toLowerCase();
    final visible = competitionCatalog.where((item) {
      final text =
          '${item.name} ${item.category} ${item.description}'.toLowerCase();
      return (_category == 'All' || item.category == _category) &&
          text.contains(query);
    });
    final featured = competitionCatalog.first;
    return ListView(
      key: const PageStorageKey('explore'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text('Logged In: ${widget.profileName}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF096C73),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Featured competition',
                    style: TextStyle(
                        color: Color(0xFFFFD15D), fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(featured.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Register by ${featured.deadline}',
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 10),
                FilledButton.tonal(
                  onPressed: available ? () => _register(featured) : null,
                  child: Text(_items.any((item) => item.id == featured.id)
                      ? 'View in my list'
                      : 'Register · ${formatRupiah(featured.price)}'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Browse competitions',
                style: Theme.of(context).textTheme.titleLarge),
            TextButton.icon(
              key: const ValueKey('addCompetition'),
              onPressed: available ? () => _edit() : null,
              icon: const Icon(Icons.add),
              label: const Text('Add $itemNoun'),
            ),
          ],
        ),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            labelText: 'Search competitions',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['All', ...itemCategories]
                .map((category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                    ))
                .toList(),
          ),
        ),
        if (visible.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text('No competitions match your search.'),
          ),
        for (final item in visible)
          Card(
            margin: const EdgeInsets.only(top: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(item.icon, size: 20, color: themeColor),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item.category)),
                  ]),
                  const SizedBox(height: 8),
                  Text(item.name,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(item.description),
                  const SizedBox(height: 8),
                  Text('Event · ${item.date}\nRegister by · ${item.deadline}'),
                  const Divider(),
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(formatRupiah(item.price),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      FilledButton.tonalIcon(
                        onPressed: available ? () => _register(item) : null,
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: Text(_items.any((saved) => saved.id == item.id)
                            ? 'View in my list'
                            : 'Register'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CompetitionEditor extends StatefulWidget {
  const _CompetitionEditor({this.item});
  final Competition? item;

  @override
  State<_CompetitionEditor> createState() => _CompetitionEditorState();
}

class _CompetitionEditorState extends State<_CompetitionEditor> {
  late final _name = TextEditingController(text: widget.item?.name);
  late final _fee = TextEditingController(text: widget.item?.price.toString());
  late String _category = widget.item?.category ?? itemCategories.first;
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _submit() {
    if (_submitted) return;
    final name = _name.text.trim();
    final feeText = _fee.text.trim();
    final price = feeText.isEmpty ? 0 : int.tryParse(feeText);
    String? error;
    if (name.isEmpty) {
      error = 'Enter a $itemNoun name.';
    } else if (price == null || price < 0 || price > 999999999) {
      error = 'Enter a whole rupiah amount from 0 to 999999999.';
    }
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    _submitted = true;
    final item = widget.item;
    final result = item == null
        ? Competition(
            id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
            name: name,
            category: _category,
            price: price!,
          )
        : item.copyWith(name: name, category: _category, price: price!);
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.item == null;
    final categories = {...itemCategories, _category};
    return Scaffold(
      appBar:
          AppBar(title: Text(creating ? 'Add $itemNoun' : 'Edit $itemNoun')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            TextField(
              key: const ValueKey('competitionName'),
              controller: _name,
              autofocus: creating,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Competition name',
                hintText: inputHintText,
                prefixIcon: Icon(itemIcon),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Text('Category', style: Theme.of(context).textTheme.titleSmall),
            Wrap(
              spacing: 8,
              children: [
                for (final category in categories)
                  ChoiceChip(
                    label: Text(category),
                    selected: category == _category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (creating || widget.item!.id.startsWith('custom-'))
              TextField(
                key: const ValueKey('entryFee'),
                controller: _fee,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Entry fee (optional)',
                  helperText: 'Leave blank for free entry.',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              )
            else
              Text('Entry fee · ${formatRupiah(widget.item!.price)}'),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('saveCompetition'),
              onPressed: _submit,
              icon: Icon(creating ? Icons.add : Icons.check),
              label: Text(creating ? 'Add to my list' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
