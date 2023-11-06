using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.VIPContext {
    public partial class GetTipsTranFilterResult {

        [DataMember]
        public List<GetTipsTranFilterAgentLst> wAgentLstData { get; set; }

        [DataMember]
        public List<GetTipsTranFilterUsrLst> wUsrLstData { get; set; }


        public List<string> wAgentLst_Display { get; set; }
        public List<string> wUsrLst_Display { get; set; }

        public string wAgentLst_Display_ToolTips { get; set; }
        public string wUsrLst_Display_ToolTips { get; set; }

        public Visibility _wVisibleToolTipsUsrLst = Visibility.Collapsed;
        public Visibility wVisibleToolTipsUsrLst {
            get { return _wVisibleToolTipsUsrLst; }
            set { _wVisibleToolTipsUsrLst = value; }
        }

        public Visibility _wVisibleToolTipsAgentLst = Visibility.Collapsed;
        public Visibility wVisibleToolTipsAgentLst {
            get { return _wVisibleToolTipsAgentLst; }
            set { _wVisibleToolTipsAgentLst = value; }
        }


        public string wStatus_display { get; set; }
        public string wPaymentMethod_display { get; set; }

        public int wAgentLst_Display_ToolTips_Count { get; set; }
        public int wUsrLst_Display_ToolTips_Count { get; set; }

        public string wAgentLst_Display_ToolTips_Count_display { get; set; }
        public string wUsrLst_Display_ToolTips_Count_display { get; set; }
    }


    public class GetTipsTranFilterAgentLst {

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public string wCName { get; set; }
    }

    public class GetTipsTranFilterUsrLst {

        [DataMember]
        public long wRowID { get; set; }

        [DataMember]
        public string wTitle { get; set; }

        [DataMember]
        public string wCName { get; set; }

        [DataMember]
        public string wName { get; set; }

        [DataMember]
        public string wUsrId { get; set; }

    }

}
