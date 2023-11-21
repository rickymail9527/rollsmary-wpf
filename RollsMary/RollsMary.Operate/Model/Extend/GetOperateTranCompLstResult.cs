namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateTranCompLstResult {
        public bool wCanEditRatio {
            get {
                return !wFromApp && wLock != 'Y';
            }
        }

        public decimal wCreditBalance {
            get {
                return (wCredit ?? 0) + (wCreditBalHKD ?? 0);
            }
        }

        public decimal? wRatioWithNull { get; set; }
    }
}
