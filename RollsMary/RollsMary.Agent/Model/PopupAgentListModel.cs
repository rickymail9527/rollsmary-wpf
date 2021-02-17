using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Controls;

namespace RollsMary.Agent.Model {
	public class PopupAgentListModel : ModelBase { 
		public List<object> pDataSet { get; set; }

		public List<PopupAgentList_Summary> pDataSet_Summary { get; set; }

		public GridView pView { get; set; }

		public string pTitle { get; set; }
	}

	public class PopupAgentList_Summary {

		public string Title { get; set; }
		public string Value { get; set; }

	}
}
