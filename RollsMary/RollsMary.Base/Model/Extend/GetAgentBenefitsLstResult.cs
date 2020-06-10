namespace RollsMary.Base.BaseService {
    public partial class GetAgentBenefitsLstResult {
        public string CountUnusedText {
            get {
                return this.CountUnused == -1 ? Share.Resources.Lang.txtUnlimited : this.CountUnused.ToString();
            }
        }
    }
}
