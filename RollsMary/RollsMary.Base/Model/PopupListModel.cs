using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Controls;

namespace RollsMary.Base.Model {

    public class PopupListModel : ModelBase {

        public List<object> pDataSet { get; set; }

        public List<PopupList_Summary> pDataSet_Summary { get; set; }

        public GridView pView { get; set; }

        public string pTitle { get; set; }

        public string pStrExtend { get; set; }//匯出報表用的
        
    }

    public class PopupList_Summary {

        public string Title { get; set; }
        public string Value { get; set; }

    }
}