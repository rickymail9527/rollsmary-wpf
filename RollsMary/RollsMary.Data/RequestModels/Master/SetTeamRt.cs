using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class SetTeamRt : BaseListRt {

        [DataMember]
        public List<GetTeamListResult> pLst { get; set; }

        [DataMember]
        public List<SetTeamMemberDTL> pDtlLst { get; set; }


    }

    public class SetTeamMemberDTL {
        public long RowID { get; set; }
        public long wTeamRID { get; set; }
        public long wUsrRID { get; set; }
        public System.DateTime wCreateDt { get; set; }
        public char wStatus { get; set; }
        public char RecordState { get; set; }
        public string wRole { get; set; }
    }
}