namespace RollsMary.Base.BaseService {
    public partial class BenefitToList_Data {
        public bool show_last_used_at {
            get {
                return this.last_used_at == null ? false : true;
            }
        }
    }
}
