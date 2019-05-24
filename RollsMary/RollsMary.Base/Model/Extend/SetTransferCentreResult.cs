namespace RollsMary.Base.BaseService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class SetTransferCentreResult {



        private string __wCName;
        public string wCName { get { return __wCName; } set { __wCName = value; this.RaisePropertyChanged("wCname"); } }


        private string __wCardCode;
        public string wCardCode { get { return __wCardCode; } set { __wCardCode = value; this.RaisePropertyChanged("wCardCode"); } }

        private decimal? __wRolling;
        public decimal? wRolling { get { return __wRolling; } set { __wRolling = value; this.RaisePropertyChanged("wRolling"); } }

        private char? __wKey;
        public char? wKey { get { return __wKey; } set { __wKey = value; this.RaisePropertyChanged("wKey"); } }
    }
}