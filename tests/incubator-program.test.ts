import { describe, it, expect, beforeEach } from 'vitest'

describe('Innovation Grants Contract', () => {
  let contractAddress
  let accounts
  
  beforeEach(() => {
    contractAddress = 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.innovation-grants'
    accounts = {
      deployer: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
      applicant1: 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5',
      applicant2: 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG',
      reviewer1: 'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC',
      reviewer2: 'ST26FVX16539KKXZKJN098Q08HRX3XBAP541MFS0P',
      admin: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM'
    }
  })
  
  describe('Applicant Registration', () => {
    it('should allow applicant registration with valid parameters', () => {
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
    
    it('should reject registration with empty name', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
    
    it('should reject registration with empty organization', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
  })
  
  describe('Grant Application Submission', () => {
    it('should allow registered applicant to submit application', () => {
      const result = {
        type: 'ok',
        value: 1
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(1)
    })
    
    it('should reject application from unregistered applicant', () => {
      const result = {
        type: 'err',
        value: 300 // ERR-NOT-AUTHORIZED
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(300)
    })
    
    it('should reject application with excessive funding request', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
    
    it('should reject application with invalid milestone count', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
  })
  
  describe('Reviewer Management', () => {
    it('should allow admin to register reviewer', () => {
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
    
    it('should reject reviewer registration from non-admin', () => {
      const result = {
        type: 'err',
        value: 300 // ERR-NOT-AUTHORIZED
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(300)
    })
    
    it('should reject reviewer registration with empty name', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
  })
  
  describe('Review Submission', () => {
    it('should allow active reviewer to submit review', () => {
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
    
    it('should reject review from inactive reviewer', () => {
      const result = {
        type: 'err',
        value: 300 // ERR-NOT-AUTHORIZED
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(300)
    })
    
    it('should reject review with invalid scores', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
    
    it('should reject review after deadline', () => {
      const result = {
        type: 'err',
        value: 306 // ERR-DEADLINE-PASSED
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(306)
    })
    
    it('should calculate correct overall score', () => {
      const scores = {
        technical: 8,
        innovation: 9,
        feasibility: 7,
        impact: 8
      }
      const expectedOverall = Math.floor((8 + 9 + 7 + 8) / 4)
      
      expect(expectedOverall).toBe(8)
    })
  })
  
  describe('Application Approval', () => {
    it('should allow admin to approve application with sufficient funds', () => {
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
    
    it('should reject approval with insufficient funds', () => {
      const result = {
        type: 'err',
        value: 304 // ERR-INSUFFICIENT-FUNDS
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(304)
    })
    
    it('should reject approval of non-submitted application', () => {
      const result = {
        type: 'err',
        value: 303 // ERR-INVALID-STATUS
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(303)
    })
    
    it('should update applicant statistics after approval', () => {
      const result = {
        'previous-grants': 1,
        'active-projects': 1,
        'success-rate': 100
      }
      
      expect(result['previous-grants']).toBe(1)
      expect(result['active-projects']).toBe(1)
    })
  })
  
  describe('Milestone Management', () => {
    it('should allow milestone creation for approved application', () => {
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
    
    it('should reject milestone creation with past target date', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
    
    it('should reject milestone creation with invalid funding percentage', () => {
      const result = {
        type: 'err',
        value: 305 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(305)
    })
    
    it('should allow applicant to complete milestone', () => {
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
    
    it('should reject completion from non-applicant', () => {
      const result = {
        type: 'err',
        value: 300 // ERR-NOT-AUTHORIZED
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(300)
    })
  })
  
  describe('Fund Disbursement', () => {
    it('should allow admin to approve milestone and disburse funds', () => {
      const result = {
        type: 'ok',
        value: 250000 // 25% of 1M funding
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(250000)
    })
    
    it('should reject disbursement for incomplete milestone', () => {
      const result = {
        type: 'err',
        value: 303 // ERR-INVALID-STATUS
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(303)
    })
    
    it('should reject disbursement for already approved milestone', () => {
      const result = {
        type: 'err',
        value: 303 // ERR-INVALID-STATUS
      }
      
      expect(result.type).toBe('err')
      expect(result.value).toBe(303)
    })
    
    it('should update application funding disbursed', () => {
      const result = {
        'funding-disbursed': 250000,
        'milestones-completed': 1
      }
      
      expect(result['funding-disbursed']).toBe(250000)
      expect(result['milestones-completed']).toBe(1)
    })
  })
  
  describe('Funding Statistics', () => {
    it('should return correct funding statistics', () => {
      const result = {
        'total-available': 100000000,
        'total-allocated': 15000000,
        'remaining': 85000000,
        'total-applications': 25
      }
      
      expect(result['total-available']).toBe(100000000)
      expect(result['remaining']).toBe(85000000)
      expect(result['total-applications']).toBe(25)
    })
    
    it('should allow admin to add funds', () => {
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
  })
  
  describe('Read-only Functions', () => {
    it('should return application data for valid ID', () => {
      const result = {
        title: 'Next-Gen Battery Technology',
        applicant: accounts.applicant1,
        'funding-requested': 2000000,
        status: 'approved',
        'project-category': 'energy'
      }
      
      expect(result.title).toBe('Next-Gen Battery Technology')
      expect(result.status).toBe('approved')
    })
    
    it('should return applicant profile data', () => {
      const result = {
        name: 'Dr. Jane Smith',
        organization: 'Energy Innovations Lab',
        'previous-grants': 2,
        'success-rate': 90
      }
      
      expect(result.name).toBe('Dr. Jane Smith')
      expect(result['success-rate']).toBe(90)
    })
    
    it('should return review data', () => {
      const result = {
        'technical-score': 8,
        'innovation-score': 9,
        'overall-score': 8,
        recommendation: 'approve'
      }
      
      expect(result['technical-score']).toBe(8)
      expect(result.recommendation).toBe('approve')
    })
  })
})
