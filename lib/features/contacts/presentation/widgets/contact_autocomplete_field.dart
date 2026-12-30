import 'package:katib/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';

/// Editable contact name field with suggestions from the saved contact list.
/// Names not selected from the list are still accepted and resolved on save.
class ContactAutocompleteField extends StatefulWidget {
  final TextEditingController controller;
  final List<Contact> contacts;
  final InputDecoration decoration;
  final String? Function(String?)? validator;
  final ValueChanged<Contact?>? onContactChanged;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;

  const ContactAutocompleteField({
    super.key,
    required this.controller,
    required this.contacts,
    required this.decoration,
    this.validator,
    this.onContactChanged,
    this.onChanged,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.words,
  });

  @override
  State<ContactAutocompleteField> createState() =>
      _ContactAutocompleteFieldState();
}

class _ContactAutocompleteFieldState extends State<ContactAutocompleteField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<Contact>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (contact) => contact.name,
      optionsBuilder: (textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        if (query.isEmpty) return const Iterable<Contact>.empty();
        return widget.contacts.where(
          (contact) => contact.name.toLowerCase().contains(query),
        );
      },
      onSelected: (contact) => widget.onContactChanged?.call(contact),
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) =>
          TextFormField(
        controller: controller,
        focusNode: focusNode,
        decoration: widget.decoration,
        validator: widget.validator,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        onChanged: (value) {
          widget.onContactChanged?.call(null);
          widget.onChanged?.call(value);
        },
        onFieldSubmitted: (_) => onFieldSubmitted(),
      ),
      optionsViewBuilder: (context, onSelected, options) {
        final matches = options.toList(growable: false);
        if (matches.isEmpty) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220, maxWidth: 520),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  final contact = matches[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.person_outline),
                    title: Text(contact.name),
                    subtitle: contact.contact?.isNotEmpty == true
                        ? Text(contact.contact!)
                        : null,
                    onTap: () => onSelected(contact),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
