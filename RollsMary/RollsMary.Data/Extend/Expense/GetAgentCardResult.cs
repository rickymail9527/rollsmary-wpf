using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ExpenseContext {

    public partial class GetAgentCardResult {
        private string _wHolderCName;

        [DataMember]
        public string wHolderCName {
            get {
                return (wCName_Last + wCName_First);                
            }
            set {
                if (!(string.IsNullOrEmpty(wCName_Last)) || !(string.IsNullOrEmpty(wCName_First))) {
                    _wHolderCName = wCName_Last + wCName_First;
                } else
                    _wHolderCName = value;
            }
        }

        private string _wHolderEName;

        [DataMember]
        public string wHolderEName {
            get {
                return (wEName_Last + wEName_First);
            }
            set { _wHolderEName = value; }
        }


    }
}