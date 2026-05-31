class FirestorePaths {
  const FirestorePaths._();

  static String user(String uid) => 'users/$uid';

  static String spaces(String uid) => '${user(uid)}/spaces';

  static String space(String uid, String spaceId) => '${spaces(uid)}/$spaceId';

  static String transactions(String uid, String spaceId) =>
      '${space(uid, spaceId)}/transactions';

  static String transaction(String uid, String spaceId, String transactionId) =>
      '${transactions(uid, spaceId)}/$transactionId';

  static String debts(String uid, String spaceId) =>
      '${space(uid, spaceId)}/debts';

  static String debt(String uid, String spaceId, String debtId) =>
      '${debts(uid, spaceId)}/$debtId';

  static String debtPayments(String uid, String spaceId) =>
      '${space(uid, spaceId)}/debtPayments';

  static String categories(String uid, String spaceId) =>
      '${space(uid, spaceId)}/categories';

  static String category(String uid, String spaceId, String categoryId) =>
      '${categories(uid, spaceId)}/$categoryId';

  static String paymentMethods(String uid, String spaceId) =>
      '${space(uid, spaceId)}/paymentMethods';

  static String paymentMethod(
    String uid,
    String spaceId,
    String paymentMethodId,
  ) => '${paymentMethods(uid, spaceId)}/$paymentMethodId';
}
