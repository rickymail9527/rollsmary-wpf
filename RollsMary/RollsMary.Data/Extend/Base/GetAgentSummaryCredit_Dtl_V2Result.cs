using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {

    public partial class GetAgentSummaryCredit_Dtl_V2Result {

        [DataMember]
        public decimal wOutstanding_CAPITAL { get { return wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT; } set { } }
        [DataMember]
        public decimal wOutstanding_CAPITAL_N { get { return wOutstanding_CAP_N + wOutstanding_MTH_N + wOutstanding_MASTER_N + wOutstanding_CREDIT_N; } set { } }
        [DataMember]
        public decimal wOutstanding_CAPITAL_OD { get { return wOutstanding_CAP_OD + wOutstanding_MTH_OD + wOutstanding_MASTER_OD + wOutstanding_CREDIT_OD; } set { } }

        [DataMember]
        public decimal wTTLOutstanding_CAPITAL { get { return wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_CAPITAL_N { get { return wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_CAPITAL_OD { get { return wTTLOutstanding_CAP_OD + wTTLOutstanding_MTH_OD + wTTLOutstanding_MASTER_OD + wTTLOutstanding_CREDIT_OD; } set { } }

        [DataMember]
        public decimal wRealOutstanding_CAPITAL { get { return wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT; } set { } }
        [DataMember]
        public decimal wRealOutstanding_CAPITAL_N { get { return wRealOutstanding_CAP_N + wRealOutstanding_MTH_N + wRealOutstanding_MASTER_N + wRealOutstanding_CREDIT_N; } set { } }
        [DataMember]
        public decimal wRealOutstanding_CAPITAL_OD { get { return wRealOutstanding_CAP_OD + wRealOutstanding_MTH_OD + wRealOutstanding_MASTER_OD + wRealOutstanding_CREDIT_OD; } set { } }

        //------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

        [DataMember]
        public decimal wOutstanding_IO { get { return wOutstanding_IOU + wOutstanding_CIO; } set { } }
        [DataMember]
        public decimal wOutstanding_IO_N { get { return wOutstanding_IOU_N + wOutstanding_CIO_N; } set { } }
        [DataMember]
        public decimal wOutstanding_IO_OD { get { return wOutstanding_IOU_OD + wOutstanding_CIO_OD; } set { } }

        [DataMember]
        public decimal wTTLOutstanding_IO { get { return wTTLOutstanding_IOU + wTTLOutstanding_CIO; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_IO_N { get { return wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N; } set { } }
        [DataMember]
        public decimal wTTLOutstanding_IO_OD { get { return wTTLOutstanding_IOU_OD + wTTLOutstanding_CIO_OD; } set { } }

        [DataMember]
        public decimal wRealOutstanding_IO { get { return wRealOutstanding_IOU + wRealOutstanding_CIO; } set { } }
        [DataMember]
        public decimal wRealOutstanding_IO_N { get { return wRealOutstanding_IOU_N + wRealOutstanding_CIO_N; } set { } }
        [DataMember]
        public decimal wRealOutstanding_IO_OD { get { return wRealOutstanding_IOU_OD + wRealOutstanding_CIO_OD; } set { } }

        //------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

        [DataMember]
        public decimal wOutstanding_Sum { get { return wTTLOutstanding_CAPITAL + wTTLOutstanding_IO + wOutstanding_CH + wTTLOutstanding_F + wTTLOutstanding_Y; } set { } }

        [DataMember]
        public decimal wOutstanding_OD_Sum { get { return wTTLOutstanding_CAPITAL_OD + wTTLOutstanding_IO_OD + wOutstanding_CH_OD + wTTLOutstanding_F_OD + wTTLOutstanding_Y_OD; } set { } }

        [DataMember]
        public decimal wRealOutstanding_Sum { get { return wRealOutstanding_CAPITAL + wRealOutstanding_IO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y; } set { } }

        [DataMember]
        public decimal wRealOutstanding_OD_Sum { get { return wRealOutstanding_CAPITAL_OD + wRealOutstanding_IO_OD + wOutstanding_CH_OD + wRealOutstanding_F_OD + wRealOutstanding_Y_OD; } set { } }            

        [DataMember]
        public decimal wOutstanding_NSettle { get { return wTTLOutstanding_F_NSettle + wTTLOutstanding_Y_NSettle; } set { } }

        [DataMember]
        public decimal wOutstanding_Store { get { return (wTTLOutstanding_F_Store + wTTLOutstanding_Y_Store) * -1; } set { } }

        

    }
}