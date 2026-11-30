import 'dart:io';

// private IPv4 and loopback only, so the api is not bound to a public address
bool isPrivateLan(InternetAddress address) {
  if (address.type != InternetAddressType.IPv4 || address.isLoopback) {
    return false;
  }
  final bytes = address.rawAddress;
  final first = bytes[0];
  final second = bytes[1];
  if (first == 10) return true;
  if (first == 172 && second >= 16 && second <= 31) return true;
  if (first == 192 && second == 168) return true;
  if (first == 169 && second == 254) return true;
  return false;
}

bool isLocalOrLan(InternetAddress address) {
  return address.isLoopback || isPrivateLan(address);
}

Future<List<InternetAddress>> lanBindAddresses() async {
  final found = <InternetAddress>[];
  final seen = <String>{};
  void add(InternetAddress address) {
    if (address.type != InternetAddressType.IPv4) return;
    if (!isLocalOrLan(address)) return;
    if (seen.add(address.address)) found.add(address);
  }

  try {
    final interfaces = await NetworkInterface.list(
      includeLoopback: true,
      type: InternetAddressType.IPv4,
    );
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        add(address);
      }
    }
  } on Object {
    add(InternetAddress.loopbackIPv4);
  }
  if (!found.any((address) => address.isLoopback)) {
    add(InternetAddress.loopbackIPv4);
  }
  return found;
}

bool includesPrivateLan(Iterable<InternetAddress> addresses) {
  return addresses.any(isPrivateLan);
}
