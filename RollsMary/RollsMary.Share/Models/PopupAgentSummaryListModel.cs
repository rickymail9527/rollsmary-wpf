using System.Collections.Generic;
using System.Windows.Controls;

namespace RollsMary.Share.Models {
    public class PopupAgentSummaryListModel : ModelBase {

        public List<object> pDataSet { get; set; }
        public List<object> pHeaderSet { get; set; }
        public GridView pView { get; set; }

        public string pTitle { get; set; }

        public string pPage { get; set; }

        public string pAgentCodeIn { get; set; }

        public string pAgentCodeIn_Auth { get; set; }

        public string pYear { get; set; }

        public string pMonth { get; set; }

        public string pCardCodeIn { get; set; }

        public string pLocation { get; set; }

        public int pCompNo { get; set; }

        public string pCageCodeIn { get; set; }

        public string pCurrCode { get; set; }

        public string pToCurrCode { get; set; }
        public string pExpGroup { get; set; }
        public string pExpType { get; set; }
        public string pYearMth { get; set; }
        public char pWithHiddenPlay { get; set; }
    }
}
