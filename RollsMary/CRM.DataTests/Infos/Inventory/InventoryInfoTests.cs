using CRM.Data.DataContext.InventoryDataContext;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Infos.Inventory.Tests {
    [TestFixture()]
    public class CRM_InventoryInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private InventoryInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            //if (__testCaseList == null)
            //    __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Inventory", "CRM");

            if (__info == null)
                __info = new InventoryInfo();
        }

        [Test()]
        public void GetItemLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetItemSerialLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemSerialLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemSerialLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetItemSerialTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemSerialResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemSerial", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetItemTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetItemSerialTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetItemSerialLstByItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemSerialLstByItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemSerialLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetItemByKeyTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemByKeyResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemByKey", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetItemCategoryLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemCategoryLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemCategoryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetItemCategoryTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemCategoryResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemCategory", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetItemCategoryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetItemCategoryResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetItemCategory", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetVendorLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVendorLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVendorLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetVendorTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVendorResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVendor", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetVendorTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetWarehouseLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetWarehouseLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetWarehouseLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetWarehouseTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetWarehouseResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetWarehouse", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetWarehouseTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetPurchaseLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPurchaseDtlLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseDtlLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPurchaseTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchase", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPurchaseDtlTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseDtlResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetPurchaseTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetPurchaseDtlTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetStockAdjustmentLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockAdjustmentItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockAdjustmentTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustment", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockAdjustmentDtlLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentDtlLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockAdjustmentDtlTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentDtlResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetStockAdjustmentTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetStockAdjustmentDtlTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetStockAdjustmentItemTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetStockAdjustmentItemLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentItemLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentItemLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetProcessLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetProcessLst_InventoryResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetProcessLst_Inventory", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockSalesTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSales", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockSalesDtlTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesDtlResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockSalesDtlLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesDtlLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockSalesItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockSalesItemLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItemLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void GetStockSalesItemLstByItemTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemLstByItemResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItemLstByItem", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetStockSalesLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetStockSalesTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetStockSalesResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetStockSales", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetStockSalesDtlTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetStockSalesItemTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetStockMovementTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovement", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockMovementDtlTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementDtlResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockMovementDtlLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementDtlLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockMovementItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockMovementItemLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementItemLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementItemLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockMovementLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementLstResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetStockMovementTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetStockMovementDtlTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetStockMovementItemTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //        RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetStockInventoryLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockInventoryLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockInventoryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPurchaseDtlLstByItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseDtlLstByItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseDtlLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockAdjustmentDtlLstByItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentDtlLstByItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentDtlLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockMovementDtlLstByItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementDtlLstByItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementDtlLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetStockSalesDtlLstByItemTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesDtlLstByItemResult)),
                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesDtlLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }
    }
}