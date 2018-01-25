using DevExpress.Xpf.Grid;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Controls;

namespace RollsMary.Base.Model {

    public class PopupDevGridModel : ModelBase {

        public List<object> pDataSet { get; set; }

        public List<PopupList_Summary> pDataSet_Summary { get; set; }

        public GridView pView { get; set; }

        public ObservableCollection<GridColumn> pCol { get; set; }

        public string pTitle { get; set; }

        public string pStrExtend { get; set; }//匯出報表用的
        

        //TreeList
        public string pKeyFieldName { get; set; }
        public string pParentFieldName { get; set; }


    }

}