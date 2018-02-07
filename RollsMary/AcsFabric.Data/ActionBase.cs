using System.Collections.Generic;
using System.Linq;

namespace AcsFabric.Data {

    public class ActionBase<T> where T : RecordBase, new() {
        private List<T> __ResultSet;
        private DbProcOf<T> __ep;
        private string __SortOption = "";
        private int __RowCount = 0;
        private ContextInfo __Ctx;
        private CommandInfo __CmdInfo;
        private SessionInfo __SessInfo;
        private PropertyBag __propBag;

        public ActionBase(ContextInfo pContextInfo, SessionInfo pSessionInfo, CommandInfo pCommandInfo) {
            __CmdInfo = pCommandInfo;
            __SessInfo = pSessionInfo;
            __Ctx = pContextInfo;

            /* Redesign how to read from config file
            if (pContextInfo.ConnectionString != "")
                __Ctx.ConnectionString = pContextInfo.ConnectionString;
            else
            {
                if (pContextInfo.DB == DBEnum.Shared)
                    __Ctx.ConnectionString = Properties.Settings.Default.V2SharedConnectionString;
                else if (pContextInfo.DB == DBEnum.Admin)
                    __Ctx.ConnectionString = Properties.Settings.Default.V2AdminConnectionString;
                else if (pContextInfo.DB == DBEnum.Brand)
                    __Ctx.ConnectionString = Properties.Settings.Default.V2BrandConnectionString;
            }
             */
        }

        public ActionBase() {
        }

        #region Update

        public List<T> Persist(List<T> pLov) {
            __ep = new DbProcOf<T>(__CmdInfo.DMCommand, __Ctx.ConnectionString);
            __ep.SessionInfo = __SessInfo.ToString();
            __ep.AddParameter(__CmdInfo.CommandParameter, pLov);
            if (__ep.Execute() == 0) {
                __ResultSet = __ep.Resultset();
                __RowCount = __ep.RowCount;
                return __ResultSet;
            }
            else
                throw new ApiException(__ep.RtnCode, __ep.ErrMessage);
        }

        public virtual List<T> Manipulate(List<T> pLov) {
            return this.Manipulate(pLov, null);
        }

        public virtual List<T> Manipulate(List<T> pLov, System.Action<T> pAction) {
            // 0 = insert, 1 = update, 2 = delete
            foreach (T rec in pLov) {
                if (pAction != null) {
                    pAction(rec);
                }
                if (rec.IsNew()) {
                    if (rec.Selected == 0) {
                        rec.RecordState = CONST.RecordState.DETACHED;
                    }
                    else {
                        rec.RecordState = CONST.RecordState.ADDED;
                    }
                }
                else if (rec.Selected == 0 && !rec.IsNew()) {
                    rec.RecordState = CONST.RecordState.DELETED;
                }
                else {
                    rec.RecordState = CONST.RecordState.MODIFIED;
                }
            }
            var query = from rp in pLov where rp.RecordState != CONST.RecordState.DETACHED select rp;
            return Persist(query.ToList<T>());
        }

        public List<T> Create(List<T> pLov) {
            pLov.ForEach(rec => rec.RecordState = CONST.RecordState.ADDED);
            return Persist(pLov);
        }

        public T Create(T pRec) {
            List<T> lov = new List<T>();
            lov.Add(pRec);
            lov.ForEach(rec => rec.RecordState = CONST.RecordState.ADDED);
            return Persist(lov).FirstOrDefault<T>();
        }

        public List<T> Update(List<T> pLov) {
            pLov.ForEach(rec => rec.RecordState = CONST.RecordState.MODIFIED);
            return Persist(pLov);
        }

        public int Update(T pRec) {
            List<T> lov = new List<T>();
            lov.Add(pRec);
            lov.ForEach(rec => rec.RecordState = CONST.RecordState.MODIFIED);
            Persist(lov);
            return __ep.RtnCode;
        }

        public int Delete(List<T> pLov) {
            pLov.ForEach(rec => rec.RecordState = CONST.RecordState.DELETED);
            Persist(pLov);
            return __ep.RtnCode;
        }

        public int Delete(T pRec) {
            List<T> lov = new List<T>();
            lov.Add(pRec);
            lov.ForEach(rec => rec.RecordState = CONST.RecordState.DELETED);
            Persist(lov);
            return __ep.RtnCode;
        }

        #endregion Update

        #region Query

        virtual public List<T> Query(List<T> pLov, int pPageNum, int pPageSize) {
            __ep = new DbProcOf<T>(__CmdInfo.QueryCommand, __Ctx.ConnectionString, pPageNum, pPageSize);
            __ep.SessionInfo = __SessInfo.ToString();
            __ep.AddParameter(__CmdInfo.CommandParameter, pLov);
            __ep.SortOption = SortOption;

            if (__ep.Execute() == 0) {
                __ResultSet = __ep.Resultset();
                __RowCount = __ep.RowCount;
                return __ResultSet;
            }
            else {
                throw new ApiException(__ep.RtnCode, __ep.ErrMessage);
            }
        }

        virtual public List<T> Query(T pRec, int pPageNum, int pPageSize) {
            List<T> lov = new List<T>();
            lov.Add(pRec);
            return Query(lov, pPageNum, pPageSize);
        }

        virtual public List<T> Query(T pRec) {
            List<T> lov = new List<T>();
            lov.Add(pRec);
            return Query(lov, 0, 0);
        }

        virtual public List<T> Query(FilterInfo pFilter) {
            Dictionary<string, string> dict = pFilter.Extras;
            List<T> lov = Helper.Transform.ToList<T>(pFilter.Extras, true);
            List<T> result = Query(lov, pFilter.Page, pFilter.PerPage);
            return result;
        }

        virtual public List<T> Query(FilterInfo pFilter, int pPageNum, int pPageSize) {
            Dictionary<string, string> dict = pFilter.Extras;
            List<T> lov = Helper.Transform.ToList<T>(pFilter.Extras, true);
            List<T> result = Query(lov, pPageNum, pPageSize);
            return result;
        }

        virtual public List<T> QueryAll(int pPageNum, int pPageSize) {
            List<T> lov = new List<T>();
            lov.Add(new T());
            return Query(lov, pPageNum, pPageSize);
        }

        virtual public List<T> QueryAll() {
            List<T> lov = new List<T>();
            lov.Add(new T());
            return Query(lov, 0, 0);
        }

        /*
        // virtual public  List<T> QueryByRowId(int pRowId, int pPageNum, int pPageSize)
        virtual public T QueryByRowId(int pRowId)
        {
            T rec = new T { RowID = pRowId };
            List<T> lst = Query(rec, 0, 0);
            if (lst.Count == 0) return null;
            return lst.FirstOrDefault<T>();
        }
         * */

        #endregion Query

        #region Properties

        public SessionInfo SessionInfo {
            get { return __SessInfo; }
            set { __SessInfo = value; }
        }

        public CommandInfo CommandInfo {
            get { return __CmdInfo; }
            set { __CmdInfo = value; }
        }

        public ContextInfo ContextInfo {
            get { return __Ctx; }
            set { __Ctx = value; }
        }

        public string SortOption {
            get { return __SortOption.Trim(); }
            set { __SortOption = value; }
        }

        public string MessageText {
            get { return __propBag.MessageText; }
            set { __propBag.MessageText = value; }
        }

        public int RowCount {
            get { return __RowCount; }
        }

        public int RtnCode {
            get { return __ep.RtnCode; }
        }

        public List<T> ResultSet {
            get { return __ResultSet; }
        }

        #endregion Properties
    }
}