using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetSMSOperateCustStatusRt : BaseRt {
        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public int pSectionNo { get; set; }

        [DataMember]
        public string pTemplateType { get; set; }

        [DataMember]
        public bool pIsUpdateRatio { get; set; }


    }
}
