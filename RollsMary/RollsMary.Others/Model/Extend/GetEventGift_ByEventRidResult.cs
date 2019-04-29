namespace RollsMary.Others.OthersService {
    public partial class GetEventGift_ByEventRidResult {
        private long _tmpRowID = 0;
        public long tmpRowID {
            get { return RowID > 0 ? RowID : _tmpRowID; ; }
            set { _tmpRowID = value; RaisePropertyChanged("tmpRowID"); }
        }


    }
}
