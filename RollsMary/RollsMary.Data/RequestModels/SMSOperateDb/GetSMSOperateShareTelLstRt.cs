using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetSMSOperateShareTelLstRt: BaseListRt {
        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public int pSectionNo { get; set; }
    }
}
