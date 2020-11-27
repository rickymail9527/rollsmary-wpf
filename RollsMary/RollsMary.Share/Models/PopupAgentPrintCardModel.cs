using System.Collections.Generic;
using System.Windows.Controls;
namespace RollsMary.Share.Models {
    public class PopupAgentPrintCardModel : ModelBase {
        public List<object> pDataSet { get; set; }
        public GridView pView { get; set; }
        public string pTitle { get; set; }
        public string pPage { get; set; }
        public string pCardNo { get; set; }
        public string pCardName { get; set; }
        public string pAgentCodeIn { get; set; }
    }
}
