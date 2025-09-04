//
//  GeoAPIModel.swift
//  GeologicalEvents
//
//  Created by Raunak Deb on 4/15/24.
//

import Foundation
struct EventList: Codable{
    var title:String?
    var description:String?
    var link: String?
    var events:[eonet]
    
}

struct eonet: Codable{
    var id:String?
    var title:String
    var description:String?
    var closed: String?
    var categories:[category]?
    var sources:[source]?
    var geometry:[geoProperties]?
    
    
}

struct category:Codable{
    var id:String?
    var title:String?
}


struct source:Codable{
    var id:String?
    var url: String?
}

struct geoProperties:Codable{
    var magnitudeValue: Int?
    var  magnitudeUnit: String?
    var date: String?
    var type: String?
    var coordinates: [Double]?
}
