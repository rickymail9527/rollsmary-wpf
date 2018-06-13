namespace RollsMary.Accounting.Model {
    public enum CheckDebitCreditSumResultType {
        Balanced = 0,
        NotBalancedWithOneSideInput,
        NotBalancedWithBothSideInput,
        BothZero,
        MoreThanOneCurrency,
    }
}
