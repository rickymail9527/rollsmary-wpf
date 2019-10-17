namespace RollsMary.Master.MasterService {
    public partial class GetRoleFunctionList_ByFunctionCdResult {
        private bool _IsFromDb = true;
        public bool IsFromDb {
            get { return _IsFromDb; }
            set { _IsFromDb = value; RaisePropertyChanged("IsFromDb"); }
        }


    }
}
