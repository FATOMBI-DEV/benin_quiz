import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:benin_quiz/providers/game_provider.dart';

class RetraitScreen extends StatefulWidget {
  const RetraitScreen({super.key});

  @override
  State<RetraitScreen> createState() => _RetraitScreenState();
}

class _RetraitScreenState extends State<RetraitScreen> {
  final _formKey = GlobalKey<FormState>();
  int _montant = 300;
  String _operateur = 'MTN';
  final _telephoneController = TextEditingController();
  bool _isLoading = false;

  final List<String> _operateurs = ['MTN', 'Moov', 'Celtis'];

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final solde = gameProvider.wallet.balance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Retrait Mobile Money'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepOrange.shade400, Colors.orange.shade400],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Carte solde
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepOrange.shade400, Colors.orange.shade400],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Votre solde',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${solde} FCFA',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Minimum de retrait: 300 FCFA',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Formulaire de retrait
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Effectuer un retrait',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Montant
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Montant (FCFA)',
                          prefixIcon: const Icon(Icons.money),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        initialValue: '300',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer un montant';
                          }
                          final montant = int.tryParse(value);
                          if (montant == null) {
                            return 'Montant invalide';
                          }
                          if (montant < 300) {
                            return 'Minimum 300 FCFA';
                          }
                          if (montant > solde) {
                            return 'Solde insuffisant';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _montant = int.tryParse(value) ?? 300;
                          });
                        },
                      ),

                      const SizedBox(height: 15),

                      // Opérateur
                      DropdownButtonFormField<String>(
                        value: _operateur,
                        decoration: InputDecoration(
                          labelText: 'Opérateur',
                          prefixIcon: const Icon(Icons.phone_android),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: _operateurs.map((op) {
                          return DropdownMenuItem(
                            value: op,
                            child: Text(op),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _operateur = value!;
                          });
                        },
                      ),

                      const SizedBox(height: 15),

                      // Téléphone
                      TextFormField(
                        controller: _telephoneController,
                        decoration: InputDecoration(
                          labelText: 'Numéro de téléphone',
                          prefixIcon: const Icon(Icons.phone),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer votre numéro';
                          }
                          if (value.length < 8) {
                            return 'Numéro invalide';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Bouton de retrait
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _effectuerRetrait,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'RETIRER',
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Historique rapide
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.history, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Dernières transactions',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...gameProvider.wallet.transactions.reversed.take(3).map((t) {
                        return ListTile(
                          leading: Icon(
                            t.type == 'gain'
                                ? Icons.add_circle
                                : t.type == 'penalite'
                                    ? Icons.remove_circle
                                    : Icons.swap_horiz,
                            color: t.type == 'gain'
                                ? Colors.green
                                : t.type == 'penalite'
                                    ? Colors.red
                                    : Colors.blue,
                          ),
                          title: Text('${t.montant > 0 ? '+' : ''}${t.montant} FCFA'),
                          subtitle: Text(t.raison ?? t.operateur ?? ''),
                          trailing: Text(
                            '${t.date.hour}:${t.date.minute}',
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _effectuerRetrait() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      final success = await gameProvider.retirerArgent(
        _montant,
        _operateur,
        _telephoneController.text,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande de retrait envoyée avec succès!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _telephoneController.dispose();
    super.dispose();
  }
}