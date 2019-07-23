namespace RollsMary.Share.Models {

    public class CRMDeptModel {

        public string wCode {get; set;}
        
        public string wCName { get; set; }

        public string wEName { get; set; }

        public long RowID { get; set; }

        public string wUserLineGrp { get; set; }

        public string wDisplayName {
            get {
                return (string.IsNullOrEmpty(wUserLineGrp))?wCName:string.Format("{0}({1})",wCName,wUserLineGrp);
                    }
        }
    }
}