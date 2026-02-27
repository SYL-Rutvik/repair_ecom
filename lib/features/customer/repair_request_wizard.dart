import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class RepairRequestWizard extends StatefulWidget {
  const RepairRequestWizard({super.key});

  @override
  State<RepairRequestWizard> createState() => _RepairRequestWizardState();
}

class _RepairRequestWizardState extends State<RepairRequestWizard> {
  String _selectedMethod = 'drop-off';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Deep dark background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CloseButton(color: Colors.white),
        title: const Text(
          "New Repair Request",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. CUSTOM PROGRESS BAR
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                _buildProgressSegment(true),
                const SizedBox(width: 8),
                _buildProgressSegment(false),
                const SizedBox(width: 8),
                _buildProgressSegment(false),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel("DEVICE TYPE"),
                  _buildDropdown("Select device type"),

                  _buildSectionLabel("BRAND & MODEL"),
                  _buildTextField("e.g. HP LaserJet Pro M404dn"),

                  _buildSectionLabel("WHAT'S THE ISSUE?"),
                  _buildTextField("e.g. Printer not connecting to WiFi"),

                  _buildSectionLabel("SERVICE METHOD"),
                  // 2. THE SELECTION GRID
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _buildServiceCard(
                        "Bring to store (drop-off)",
                        LucideIcons.store,
                        'drop-off',
                      ),
                      _buildServiceCard(
                        "On-site visit (home/office)",
                        LucideIcons.home,
                        'onsite',
                      ),
                      _buildServiceCard(
                        "Pickup & return",
                        LucideIcons.truck,
                        'pickup',
                      ),
                      _buildServiceCard(
                        "Courier shipping",
                        LucideIcons.package,
                        'courier',
                      ),
                    ],
                  ),

                  _buildSectionLabel("DESCRIPTION"),
                  _buildLargeTextField(
                    "Please describe the problem in detail. When did it start? What have you tried so far?",
                  ),

                  _buildSectionLabel("ADDRESS & LOCATION"),
                  _buildTextField(
                    "Full street address, apartment, suite, etc.",
                  ),
                  const SizedBox(height: 12),
                  _buildLocationButton(),

                  const SizedBox(height: 30),

                  // 3. SUBMIT BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 10,
                        shadowColor: const Color(0xFF2563EB).withOpacity(0.5),
                      ),
                      onPressed: () {},
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Submit Request",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildProgressSegment(bool isActive) {
    return Expanded(
      child: Container(
        height: 4,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2563EB) : Colors.white12,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 10),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white60,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTextField(String hint) {
    return TextField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFF1E293B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDropdown(String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          dropdownColor: const Color(0xFF1E293B),
          hint: Text(
            hint,
            style: const TextStyle(color: Colors.white24, fontSize: 14),
          ),
          items: [],
          onChanged: (val) {},
        ),
      ),
    );
  }

  Widget _buildServiceCard(String title, IconData icon, String value) {
    bool isSelected = _selectedMethod == value;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.transparent : const Color(0xFF1E293B),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    const Color(0xFF2563EB).withOpacity(0.2),
                    Colors.transparent,
                  ],
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF2563EB) : Colors.white38,
              size: 28,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? const Color(0xFF2563EB) : Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLargeTextField(String hint) {
    return TextField(
      maxLines: 4,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFF1E293B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildLocationButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(LucideIcons.mapPin, color: Colors.white38, size: 18),
          SizedBox(width: 10),
          Text(
            "Set current GPS location",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Spacer(),
          Icon(Icons.chevron_right, color: Colors.white38),
        ],
      ),
    );
  }
}
