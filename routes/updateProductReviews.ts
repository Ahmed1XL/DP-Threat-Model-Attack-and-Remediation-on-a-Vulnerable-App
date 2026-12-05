/*
 * Copyright (c) 2014-2026 Bjoern Kimminich & the OWASP Juice Shop contributors.
 * SPDX-License-Identifier: MIT
 */

import { type Request, type Response, type NextFunction } from 'express'

import * as challengeUtils from '../lib/challengeUtils'
import { challenges } from '../data/datacache'
import * as security from '../lib/insecurity'
import * as db from '../data/mongodb'

// vuln-code-snippet start noSqlReviewsChallenge forgedReviewChallenge
export function updateProductReviews () {
  return (req: Request, res: Response, next: NextFunction) => {
    const user = security.authenticatedUsers.from(req)

    if (!user?.data?.email) {
      res.status(401).json({ error: 'Unauthorized' })
      return
    }

    const { id, message } = req.body ?? {}
    if (typeof id !== 'string' || id.trim() === '' || typeof message !== 'string') {
      res.status(400).json({ error: 'Invalid review ID or message.' })
      return
    }

    db.reviewsCollection.update(
      { _id: id, author: user.data.email },
      { $set: { message } },
      { multi: false }
    ).then(
      (result: { modified: number, original: Array<{ author: any }> }) => {
        challengeUtils.solveIf(challenges.noSqlReviewsChallenge, () => { return result.modified > 1 }) // vuln-code-snippet hide-line
        challengeUtils.solveIf(challenges.forgedReviewChallenge, () => { return user?.data && result.original[0] && result.original[0].author !== user.data.email && result.modified === 1 }) // vuln-code-snippet hide-line

        if (result.modified === 0) {
          res.status(404).json({ error: 'Review not found' })
          return
        }

        res.json({
          status: 'success',
          data: {
            modified: result.modified
          }
        })
      }, (err: unknown) => {
        res.status(500).json(err)
      })
  }
}
// vuln-code-snippet end noSqlReviewsChallenge forgedReviewChallenge