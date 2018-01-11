namespace RollsMary.Operate.OperateDbService {
    public partial class OP_RouteHist {
        public string wTableNoStr {
            get {
                return wTableNo.PadLeft(6, '0');
            }
        }
    }
}
