using System;
using System.Runtime.Serialization;
// 2.1	Get Agent Summary
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetShiftUser_OperateFollowRt : BaseListRt {
        [DataMember]
        public System.Xml.Linq.XElement pXML { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public long pOperateLocationGrp { get; set; }

        //[DataMember]
        //public int pCompNo { get; set; }

        //[DataMember]
        //public string pDeptCode { get; set; }

        [DataMember]
        public char pShift { get; set; }

        [DataMember]
        public long pRejectUsr { get; set; }

        [DataMember]
        public DateTime pSetDatetime { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
    }

}
