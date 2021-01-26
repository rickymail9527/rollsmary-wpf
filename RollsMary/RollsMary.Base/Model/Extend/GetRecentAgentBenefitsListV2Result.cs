namespace RollsMary.Base.BaseService {
    public partial class GetRecentAgentBenefitsListV2Result {
        public string CountUnusedText {
            get {
                return this.CountUnused == -1 ? Share.Resources.Lang.txtUnlimited : this.CountUnused.ToString();
            }
        }

        public bool IsVisLastUseAt {
            get {
                return this.UsedTime == null ? false : true;
            }
        }
    }
}
