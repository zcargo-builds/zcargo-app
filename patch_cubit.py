p = 'lib/features/wallet/cubit/wallet_cubit.dart'
s = open(p, encoding='utf-8').read()
anchor = """      error: walletResult.errorOrNull ?? txResult.errorOrNull,
    );
  }
}"""
new = """      error: walletResult.errorOrNull ?? txResult.errorOrNull,
    );
  }

  /// شحن الرصيد — POST /v1/wallets/:accountId/topup
  Future<bool> topUp(double amount) async {
    final accountId = state.accountId;
    if (accountId == null || amount <= 0) return false;
    final result = await _repository.topUp(accountId, amount);
    if (isClosed) return false;
    final error = result.errorOrNull;
    if (error != null) {
      emit(state.copyWith(error: error));
      return false;
    }
    await load();
    return true;
  }
}"""
assert anchor in s, 'cubit tail'
s = s.replace(anchor, new, 1)
open(p, 'w', encoding='utf-8').write(s)
print('cubit patched')
