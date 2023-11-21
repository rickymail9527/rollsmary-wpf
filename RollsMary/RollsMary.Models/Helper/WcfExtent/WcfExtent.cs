namespace RollsMary.Models.RollsMaryService {

    public partial class spqOperateTranCompListResult {

        public bool wCanEditRatio {
            get { return !wFromApp; }
        }
    }
}