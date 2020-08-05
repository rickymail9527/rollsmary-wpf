namespace RollsMary.Share.Global.Constants {
    public enum AgentApplicationStatus {
        UNKNOWN,
        REVIEWING = 'W',
        PENDING = 'P',//申請中
        APPROVED = 'A',
        REJECTED = 'R',
        CANCELLED = 'C',
        //DEPTFELLOW = 'F',
        DEPTCOMPLETE = 'M',
        DEPTCANCEL = 'T'
    }
}
