using GalaSoft.MvvmLight;
using System.Collections.Generic;
using System.Windows.Markup;

namespace RollsMary.Accounting.Model {
    public class LevelModel : ObservableObject {
        private long _rowID = -1;
        private string _id = "";
        private string _parentID = "";
        private int? _level = -1;
        private string _name = "";
        private string _eName = "";
        private bool _visible = false;
        private string _acctNo = "";
        private string _expireStr = "";

        public long RowID { get { return _rowID; } set { _rowID = value; } }
        public string ID { get { return _id; } set { _id = value; } }
        public string ParentID { get { return _parentID; } set { _parentID = value; } }
        public string Name { get { return _name; } set { _name = value; } }
        public string EName { get { return _eName; } set { _eName = value; } }
        public string AcctNo { get { return _acctNo; } set { _acctNo = value; } }
        public int? Level { get { return _level; } set { _level = value; } }
        public bool Visible { get { return _visible; } set { _visible = value; RaisePropertyChanged("Visible"); } }
        public string ExpireStr { get { return _expireStr; } set { _expireStr = value; } }
    }

    [ContentProperty("LevelOneList")]
    public class LevelZero : LevelModel {
        public List<LevelOne> LevelOneList {
            get;
            set;
        }

        public LevelZero() {
            LevelOneList = new List<LevelOne>();
        }
    }

    [ContentProperty("LevelTwoList")]
    public class LevelOne : LevelModel {
        public List<LevelTwo> LevelTwoList {
            get;
            set;
        }

        public LevelOne() {
            LevelTwoList = new List<LevelTwo>();
        }
    }

    [ContentProperty("LevelThreeList")]
    public class LevelTwo : LevelModel {
        public List<LevelThree> LevelThreeList {
            get;
            set;
        }

        public LevelTwo() {
            LevelThreeList = new List<LevelThree>();
        }
    }

    [ContentProperty("LevelFourList")]
    public class LevelThree : LevelModel {
        public List<LevelFour> LevelFourList {
            get;
            set;
        }

        public LevelThree() {
            LevelFourList = new List<LevelFour>();
        }
    }

    public class LevelFour : LevelModel {

    }
}
