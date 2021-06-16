using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetKPICommSetRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMth { get; set; }


        [DataMember]
        public long pDeptRID { get; set; }

        [DataMember]
        public string pGroup { get; set; }

        [DataMember]
        public string pAddRecord { get; set; }

        [DataMember]
        public string pTeamLocation { get; set; }
    }
}
