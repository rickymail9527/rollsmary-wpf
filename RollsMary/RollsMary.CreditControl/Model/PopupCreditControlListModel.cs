using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Controls;

namespace RollsMary.CreditControl.Model {

    public class PopupCreditControlListModel : ModelBase {

        public List<object> pDataSet { get; set; }

        //public List<PopupList_Summary> pDataSet_Summary { get; set; }

        public GridView pView { get; set; }

        public string pTitle { get; set; }

        public string pPage { get; set; }

        public string pAgentCodeIn { get; set; }
        public string pYear { get; set; }

        public string pMonth { get; set; }

        public string pCardCodeIn { get; set; }

        public string pLocation { get; set; }

        public int pCompNo { get; set; }

        public string pCageCodeIn { get; set; }

        public string pCurrCode { get; set; }

        public char pIsFreezed { get; set; }

        public char pShowSubsidiary { get; set; }
    }
}