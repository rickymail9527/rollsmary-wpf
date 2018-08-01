using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SetProcessSMSModel {
        public List<eSMSExten> pDataSMS { get; set; }
        public List<eSMSMessage> pDataSMSMsg { get; set; }
        public List<eSMSTelDtl> pDataSMSTelDtl { get; set; }
        public char? pActionType { get; set; }
        public int? pMainCompNo { get; set; }
        public string pNonceToken { get; set; }
    }

    public class eSMSExten {
        public long? RowID { get; set; }
        public int? wCompNo { get; set; }
        public string wCageCodeIn { get; set; }
        public DateTime? wDate { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public string wShift { get; set; }
        public string wSendGrp { get; set; }
        public string wMessage { get; set; }
        public DateTime? wSendDateTime { get; set; }
        public string wType { get; set; }
        public string wLineGrp { get; set; }
        public string wStatus { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public string wRelatedAgentCodeIn { get; set; }
        public int? wRoomId { get; set; }
        public char? wIsSentUpLvl { get; set; }
        public string wBatchNo { get; set; }
        public int? wAgentLevel { get; set; }
        public long? wReferRid { get; set; }
        public DateTime? wActionDt { get; set; }
        public string wCRMTel { get; set; }
        public string wSendType { get; set; }
        /// <summary>
        /// For Operate Db sms
        /// </summary>
        public string wLocationGrp { get; set; }
        public int? wDefaultMainCompNo { get; set; }
        public DateTime? wCompShiftDate { get; set; }
        public string wSmsStaffCage { get; set; }
        /// <summary>
        /// Operate Lst界面需要wStatusSMS短訊狀態需要分局
        /// </summary>
        public int? wSectionNo { get; set; }
    }

    public class eSMSMessage {
        public long? wRefRowID { get; set; }
        public string wLang { get; set; }
        public string wMessage { get; set; }
    }

    public class eSMSTelDtl {
        public string wLang { get; set; }
        public string wTelNo { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wSMSGrp { get; set; }
        public char? wIsUOSMS { get; set; }
        public char? wIsUOApp { get; set; }
        public char? wIsIntApp { get; set; }
        public char? wIsSunPeople { get; set; }
        public char? wIsSunPeopleID { get; set; }
    }
}