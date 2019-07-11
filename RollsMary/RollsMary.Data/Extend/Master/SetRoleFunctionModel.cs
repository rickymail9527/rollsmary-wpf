using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MasterContext {

    [DataContract]
    public class SetRoleFunctionModel {

        [DataMember]
        public long wRoleRid { get; set; }

        [DataMember]
        public int? wCompNo { get; set; }

        [DataMember]
        public string wCageCodeIn { get; set; }

        [DataMember]
        public string wRoleCd { get; set; }

        [DataMember]
        public string wFunctionCd { get; set; }

        [DataMember]
        public string wActionType { get; set; }

        [DataMember]
        public char wRoleStatus { get; set; }

        [DataMember]
        public long wCrtBy { get; set; }
    }
}