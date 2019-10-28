using System;
using System.Runtime.Serialization;
// 2.1	Get Agent Summary
namespace RollsMary.Data.RequestModels.WebApi {
    /// <summary>
    /// R#26556 Update 2017-2-4 抽人的時候不再用wDeptCode，轉用wType，營運不再用wDutyCompNo，用wOperateLocationGrp
    /// </summary>
    [DataContract]
    public class OP_GetAllShiftUserRt : BaseListRt {
        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public long pOperateLocationGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        //[DataMember]
        //public string pDeptCode { get; set; }

        [DataMember]
        public char pShift { get; set; }

        [DataMember]
        public DateTime pSetDatetime { get; set; }
    }

}
