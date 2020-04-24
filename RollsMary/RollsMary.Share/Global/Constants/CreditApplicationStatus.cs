namespace RollsMary.Share.Global.Constants {
    public enum CreditApplicationStatus {
        UNKNOWN,
        REVIEWING = 'W',
        PENDING = 'P',//申請中
        APPROVED = 'A',
        REJECTED = 'R',
        CANCELLED = 'C',
        CAGECOMPLETE = 'M',
        CAGECANCEL = 'T'
    }
}
