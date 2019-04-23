using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetInvokeUpdateMUsrRt : BaseRt {
        [DataMember]
        public long? wRowID { get; set; }
        [DataMember]
        public int? wCompNo { get; set; }
        [DataMember]
        public string wCageCodeIn { get; set; }
        [DataMember]
        public string wUsrId { get; set; }
        [DataMember]
        public string wPass { get; set; }
        [DataMember]
        public string wRoleCd { get; set; }
        [DataMember]
        public string wTitle { get; set; }
        [DataMember]
        public string wCName { get; set; }
        [DataMember]
        public string wName { get; set; }
        [DataMember]
        public string wEmail { get; set; }
        [DataMember]
        public string wLineGrp { get; set; }
        [DataMember]
        public string wStatus { get; set; }
        [DataMember]
        public DateTime? wLstLogin { get; set; }
        [DataMember]
        public DateTime? wLstFailed { get; set; }
        [DataMember]
        public short? wFailCnt { get; set; }
        [DataMember]
        public long? wCrtBy { get; set; }
        [DataMember]
        public DateTime? wCrtDt { get; set; }
        [DataMember]
        public long? wUpdBy { get; set; }
        [DataMember]
        public DateTime? wUpdDt { get; set; }
        [DataMember]
        public DateTime? wTerminationDate { get; set; }
        [DataMember]
        public string wActionCode { get; set; }
        [DataMember]
        public string wDept { get; set; }
        [DataMember]
        public string wSysLang { get; set; }
        [DataMember]
        public DateTime? wACExpiryDate { get; set; }
        [DataMember]
        public DateTime? wPwdExpiryDate { get; set; }
        [DataMember]
        public string wStaffSMS { get; set; }
        [DataMember]
        public string wDomain { get; set; }
        [DataMember]
        public string wUserDefActionCode { get; set; }
        [DataMember]
        public string wStaffCardActionCode { get; set; }
        [DataMember]
        public DateTime? wCardActCodeCrtDt { get; set; }
    }
}
