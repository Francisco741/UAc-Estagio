//
//  PagingAPIModel.swift
//  ScoreSync
//
//  Created by Arruda, Francisco on 04/06/2025.
//

// MARK: - Paging
struct PagingAPIModel: Decodable {
    let current: Int
    let total: Int
}
