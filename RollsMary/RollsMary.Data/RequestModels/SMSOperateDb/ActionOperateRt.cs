using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class ActionOperateRt : BaseRt {

        [DataMember]
        public int pCompMainNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        //[DataMember]
        //public spqOperateTranDtlListResult pOperateTranDtl { get; set; }

        //[DataMember]
        //public List<spqOperateTranCompListResult> pOperateTranCompLst { get; set; }

        //[DataMember]
        //public List<eOperateTranIOU> pOperateTranIOULst { get; set; }
    }
}