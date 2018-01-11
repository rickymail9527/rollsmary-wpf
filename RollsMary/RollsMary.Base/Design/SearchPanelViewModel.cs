using System.Windows;

using RollsMary.Base.Model;

namespace RollsMary.Base.Design {

    public class SearchPanelViewModel : ViewModel.ViewModelBase {

        public Visibility VisAdv {
            get { return Visibility.Collapsed; }
        }

        #region Function

        private Visibility Get_Vis(SearchControl pControl, ParentPanel pPanel) {
            if (pPanel == ParentPanel.AdvPanel) {
                return Visibility.Collapsed;
            }
            else {
                return Visibility.Visible;
            }
        }

        #endregion Function

        #region wAgentCode

        public int SeqwAgentCode {
            get {
                return 1;
            }
        }

        public Visibility NViswAgentCode {
            get {
                return Get_Vis(SearchControl.AgentCode, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswAgentCode {
            get {
                return Get_Vis(SearchControl.AgentCode, ParentPanel.AdvPanel);
            }
        }

        #endregion wAgentCode

        #region wAgentCode2

        public int SeqwAgentCode2 {
            get {
                return 1;
            }
        }

        public Visibility NViswAgentCode2 {
            get {
                return Get_Vis(SearchControl.AgentCode, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswAgentCode2 {
            get {
                return Get_Vis(SearchControl.AgentCode, ParentPanel.AdvPanel);
            }
        }

        #endregion wAgentCode

        #region wLocation

        public int SeqwLocation {
            get {
                return 2;
            }
        }

        public Visibility NViswLocation {
            get {
                return Get_Vis(SearchControl.Location, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswLocation {
            get {
                return Get_Vis(SearchControl.Location, ParentPanel.AdvPanel);
            }
        }

        #endregion wLocation

        #region wDate

        public int SeqwDate {
            get {
                return 3;
            }
        }

        public Visibility NViswDate {
            get {
                return Get_Vis(SearchControl.Date, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDate {
            get {
                return Get_Vis(SearchControl.Date, ParentPanel.AdvPanel);
            }
        }

		#endregion wDate

		#region wDate2

		public int SeqwDate2 {
			get {
				return 3;
			}
		}

		public Visibility NViswDate2 {
			get {
				return Get_Vis(SearchControl.Date, ParentPanel.NormalPanel);
			}
		}

		public Visibility AViswDate2 {
			get {
				return Get_Vis(SearchControl.Date, ParentPanel.AdvPanel);
			}
		}

		#endregion wDate

		#region wDateTimePeriod

		public int SeqwDateTimePeriod {
            get {
                return 4;
            }
        }

        public Visibility NViswDateTimePeriod {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.AdvPanel);
            }
        }

        #endregion wDateTimePeriod

        #region wDateTimePeriod2

        public int SeqwDateTimePeriod2 {
            get {
                return 4;
            }
        }

        public Visibility NViswDateTimePeriod2 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod2 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.AdvPanel);
            }
        }

        #endregion wDateTimePeriod

        #region wDateTimePeriod3

        public int SeqwDateTimePeriod3 {
            get {
                return 4;
            }
        }

        public Visibility NViswDateTimePeriod3 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod3 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.AdvPanel);
            }
        }

        #endregion wDateTimePeriod

        #region wDateTimePeriod4

        public int SeqwDateTimePeriod4 {
            get {
                return 4;
            }
        }

        public Visibility NViswDateTimePeriod4 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswDateTimePeriod4 {
            get {
                return Get_Vis(SearchControl.DateTimePeriod, ParentPanel.AdvPanel);
            }
        }

        #endregion wDateTimePeriod

        #region wCompany

        public int SeqwCompany {
            get {
                return 5;
            }
        }

        public Visibility NViswCompany {
            get {
                return Get_Vis(SearchControl.Company, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCompany {
            get {
                return Get_Vis(SearchControl.Company, ParentPanel.AdvPanel);
            }
        }

        #endregion wCompany

        #region wCompany2

        public int SeqwCompany2 {
            get {
                return 5;
            }
        }

        public Visibility NViswCompany2 {
            get {
                return Get_Vis(SearchControl.Company, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCompany2 {
            get {
                return Get_Vis(SearchControl.Company, ParentPanel.AdvPanel);
            }
        }

        #endregion wCompany

        #region wRole

        public int SeqwRole {
            get {
                return 6;
            }
        }

        public Visibility NViswRole {
            get {
                return Get_Vis(SearchControl.Role, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswRole {
            get {
                return Get_Vis(SearchControl.Role, ParentPanel.AdvPanel);
            }
        }

        #endregion wRole

        #region wCurrCode

        public int SeqwCurrCode {
            get {
                return 7;
            }
        }

        public Visibility NViswCurrCode {
            get {
                return Get_Vis(SearchControl.CurrCode, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCurrCode {
            get {
                return Get_Vis(SearchControl.CurrCode, ParentPanel.AdvPanel);
            }
        }

        #endregion wCurrCode

        #region wUcList1

        public int SeqUcList1 {
            get {
                return 9;
            }
        }

        public Visibility NVisUcList1 {
            get {
                return Get_Vis(SearchControl.UcList1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList1 {
            get {
                return Get_Vis(SearchControl.UcList1, ParentPanel.AdvPanel);
            }
        }

        #endregion wUcList1

        #region wUcList2

        public int SeqUcList2 {
            get {
                return 9;
            }
        }

        public Visibility NVisUcList2 {
            get {
                return Get_Vis(SearchControl.UcList2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList2 {
            get {
                return Get_Vis(SearchControl.UcList2, ParentPanel.AdvPanel);
            }
        }

        #endregion wUcList2

        #region wUcList3

        public int SeqUcList3 {
            get {
                return 9;
            }
        }

        public Visibility NVisUcList3 {
            get {
                return Get_Vis(SearchControl.UcList3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList3 {
            get {
                return Get_Vis(SearchControl.UcList3, ParentPanel.AdvPanel);
            }
        }

        #endregion wUcList3

        #region wUcList4

        public int SeqUcList4 {
            get {
                return 9;
            }
        }

        public Visibility NVisUcList4 {
            get {
                return Get_Vis(SearchControl.UcList4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList4 {
            get {
                return Get_Vis(SearchControl.UcList4, ParentPanel.AdvPanel);
            }
        }

        #endregion wUcList4

        #region wUcList5

        public int SeqUcList5 {
            get {
                return 9;
            }
        }

        public Visibility NVisUcList5 {
            get {
                return Get_Vis(SearchControl.UcList4, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcList5 {
            get {
                return Get_Vis(SearchControl.UcList4, ParentPanel.AdvPanel);
            }
        }

        #endregion wUcList4

        #region wText1

        public int SeqwText1 {
            get {
                return 13;
            }
        }

        public Visibility NViswText1 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText1 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.AdvPanel);
            }
        }

        public string wText1Text { get { return "text"; } }

        #endregion wText1

        #region wText2

        public int SeqwText2 {
            get {
                return 13;
            }
        }

        public Visibility NViswText2 {
            get {
                return Get_Vis(SearchControl.Text2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText2 {
            get {
                return Get_Vis(SearchControl.Text2, ParentPanel.AdvPanel);
            }
        }

        public string wText2Text { get { return "text"; } }

        #endregion wText2

        #region wText3

        public int SeqwText3 {
            get {
                return 13;
            }
        }

        public Visibility NViswText3 {
            get {
                return Get_Vis(SearchControl.Text3, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText3 {
            get {
                return Get_Vis(SearchControl.Text3, ParentPanel.AdvPanel);
            }
        }

        public string wTex32Text { get { return "text"; } }

        #endregion 

        #region wText4

        public int SeqwText4 {
            get {
                return 13;
            }
        }

        public Visibility NViswText4 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText4 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.AdvPanel);
            }
        }

        public string wText4Text { get { return "text"; } }

        #endregion 

        #region wText5

        public int SeqwText5 {
            get {
                return 13;
            }
        }

        public Visibility NViswText5 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswText5 {
            get {
                return Get_Vis(SearchControl.Text1, ParentPanel.AdvPanel);
            }
        }

        public string wText5Text { get { return "text"; } }

        #endregion 

        #region wCheckBox1
        public int SeqwCheckBox1 {
            get {
                return 15;
            }
        }

        public Visibility NViswCheckBox1 {
            get {
                return Get_Vis(SearchControl.CheckBox1, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox1 {
            get {
                return Get_Vis(SearchControl.CheckBox1, ParentPanel.AdvPanel);
            }
        }

        public string wCheckBox1Text { get { return "CheckBox1"; } }
        #endregion

        #region wCheckBox2
        public int SeqwCheckBox4 {
            get {
                return 16;
            }
        }

        public Visibility NViswCheckBox4 {
            get {
                return Get_Vis(SearchControl.CheckBox2, ParentPanel.NormalPanel);
            }
        }

        public Visibility AViswCheckBox4 {
            get {
                return Get_Vis(SearchControl.CheckBox2, ParentPanel.AdvPanel);
            }
        }

        public string wCheckBox4Text { get { return "CheckBox2"; } }
        #endregion

        #region UcDateShift
        public int SeqUcDateShift {
            get {
                return 17;
            }
        }

        public Visibility NVisUcDateShift {
            get {
                return Get_Vis(SearchControl.DateShift, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcDateShift {
            get {
                return Get_Vis(SearchControl.DateShift, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange

        public int SeqUcIntRange {
            get {
                return 18;
            }
        }

        public Visibility NVisUcIntRange {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange2

        public int SeqUcIntRange2 {
            get {
                return 19;
            }
        }

        public Visibility NVisUcIntRange2 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange2 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange3

        public int SeqUcIntRange3 {
            get {
                return 19;
            }
        }

        public Visibility NVisUcIntRange3 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange3 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange4

        public int SeqUcIntRange4 {
            get {
                return 19;
            }
        }

        public Visibility NVisUcIntRange4 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange4 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange5

        public int SeqUcIntRange5 {
            get {
                return 19;
            }
        }

        public Visibility NVisUcIntRange5 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange5 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange6

        public int SeqUcIntRange6 {
            get {
                return 19;
            }
        }

        public Visibility NVisUcIntRange6 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange6 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange7

        public int SeqUcIntRange7 {
            get {
                return 19;
            }
        }

        public Visibility NVisUcIntRange7 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange7 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region UcIntRange8

        public int SeqUcIntRange8 {
            get {
                return 19;
            }
        }

        public Visibility NVisUcIntRange8 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisUcIntRange8 {
            get {
                return Get_Vis(SearchControl.UcIntRange, ParentPanel.AdvPanel);
            }
        }

        #endregion

        #region SeqUcCustomerID

        public int SeqUcCustomerID {
            get {
                return 20;
            }
        }

        public Visibility NVisCustomerID {
            get {
                return Get_Vis(SearchControl.UcCustomerID, ParentPanel.NormalPanel);
            }
        }

        public Visibility AVisCustomerID {
            get {
                return Get_Vis(SearchControl.UcCustomerID, ParentPanel.AdvPanel);
            }
        }

		#endregion

		#region SeqUcDepartment

		public int SeqUcDepartment {
			get {
				return 20;
			}
		}

		public Visibility NVisDepartment {
			get {
				return Get_Vis(SearchControl.UcDepartment, ParentPanel.NormalPanel);
			}
		}

		public Visibility AVisDepartment {
			get {
				return Get_Vis(SearchControl.UcDepartment, ParentPanel.AdvPanel);
			}
		}

		#endregion
		
	}
}