@ActionAllotmentHotel
Feature: ActionAllotmentHotel
	房間配額數量管理


Background:
    Given setup db instance

Scenario: Test ActionAllotmentHotel
	Given load hotel room data and select hotel and room
    And these following parameters for AllotmentHotel
       | wIsSpecialDate | wStartDate | wStatus | wSeqNo | wCrtBy         | wUpdBy         | wDepartment |
       | N              | 2018-01-18 | A       | 433    | 10000000010001 | 10000000010001 | IT          |

	When I press save AllotmentHotel

	Then the result should return RowID

    Given load AllotmentGroup data and select AllotmentGroup
    
    And these flollowing parameters for AllotmentHotelDtl
        | wSunQty | wMonQty | wTueQty | wWedQty | wThuQty | wFriQty | wSatQty | wSeqNo | wCrtBy         | wUpdBy         |
        | 10      | 10      | 10      | 10      | 10      | 20      | 20      | 0      | 10000000010001 | 10000000010001 |
        | 20      | 20      | 20      | 20      | 20      | 50      | 50      | 0      | 10000000010001 | 10000000010001 |

    When I press save AllotmentHotelDtl

    Then GetAllotmentHotel should get data

    When I delete AllotmentHotel

    Then GetAllotmentHotel should query nothing
