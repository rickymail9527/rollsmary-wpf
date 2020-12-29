using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {

    public partial class GetCapitalTran_Store_RefNoResult {
        private string _wProgramName;

        [DataMember]
        public string wProgramName { get { return ProgramRefNo + " - " + ProgramName; } set { _wProgramName = value; } }

    }
}