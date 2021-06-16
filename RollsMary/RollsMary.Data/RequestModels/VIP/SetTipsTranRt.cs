using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.VIP {
    public class SetTipsTranRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public List<AgentLstDataModel> pAgentList { get; set; }

        [DataMember]
        public List<StaffLstDataModel> pStaffList { get; set; }

        [DataMember]
        public string pCurrencyCode { get; set; }

        [DataMember]
        public decimal pAmount { get; set; }

        [DataMember]
        public string pPaymentMethod { get; set; }

        [DataMember]
        public string pManagerRemark { get; set; }

        [DataMember]
        public long pManagerUsrId { get; set; }

        [DataMember]
        public long pUpdUsrId { get; set; }

        [DataMember]
        public char pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/


        //Deposit parameter
        [DataMember]
        public string pRefInvoiceNo { get; set; }

        [DataMember]
        public string pRefCurrencyCode { get; set; }

        [DataMember]
        public decimal pRefAmount { get; set; }

        [DataMember]
        public string pDepositorRemark { get; set; }

        [DataMember]
        public long pDepositorUsrId { get; set; }


    }

    public class AgentLstDataModel {
        [DataMember]
        public long wAgentCodeIn { get; set; }

    }

    public class StaffLstDataModel {
        [DataMember]
        public long wUsrID { get; set; }

    }

}
