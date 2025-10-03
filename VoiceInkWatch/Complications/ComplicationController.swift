import ClockKit
import SwiftUI

class ComplicationController: NSObject, CLKComplicationDataSource {
    
    // MARK: - Complication Configuration
    
    func getComplicationDescriptors(handler: @escaping ([CLKComplicationDescriptor]) -> Void) {
        let descriptors = [
            CLKComplicationDescriptor(
                identifier: "com.prakashjoshipax.VoiceInk.complication",
                displayName: "VoiceInk",
                supportedFamilies: [
                    .circularSmall,
                    .modularSmall,
                    .modularLarge,
                    .utilitarianSmall,
                    .utilitarianSmallFlat,
                    .utilitarianLarge,
                    .extraLarge,
                    .graphicCorner,
                    .graphicBezel,
                    .graphicCircular,
                    .graphicRectangular,
                    .graphicExtraLarge
                ]
            )
        ]
        
        handler(descriptors)
    }
    
    // MARK: - Timeline Configuration
    
    func getTimelineEndDate(for complication: CLKComplication, withHandler handler: @escaping (Date?) -> Void) {
        // Complications don't need updates unless user records something
        handler(nil)
    }
    
    func getPrivacyBehavior(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationPrivacyBehavior) -> Void) {
        handler(.showOnLockScreen)
    }
    
    // MARK: - Timeline Population
    
    func getCurrentTimelineEntry(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationTimelineEntry?) -> Void) {
        guard let template = makeTemplate(for: complication.family) else {
            handler(nil)
            return
        }
        
        let entry = CLKComplicationTimelineEntry(date: Date(), complicationTemplate: template)
        handler(entry)
    }
    
    func getTimelineEntries(for complication: CLKComplication, after date: Date, limit: Int, withHandler handler: @escaping ([CLKComplicationTimelineEntry]?) -> Void) {
        // No future entries needed
        handler(nil)
    }
    
    // MARK: - Sample Templates
    
    func getLocalizableSampleTemplate(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationTemplate?) -> Void) {
        handler(makeTemplate(for: complication.family))
    }
    
    // MARK: - Template Creation
    
    private func makeTemplate(for family: CLKComplicationFamily) -> CLKComplicationTemplate? {
        switch family {
        case .circularSmall:
            return makeCircularSmallTemplate()
        case .modularSmall:
            return makeModularSmallTemplate()
        case .modularLarge:
            return makeModularLargeTemplate()
        case .utilitarianSmall, .utilitarianSmallFlat:
            return makeUtilitarianSmallTemplate()
        case .utilitarianLarge:
            return makeUtilitarianLargeTemplate()
        case .extraLarge:
            return makeExtraLargeTemplate()
        case .graphicCorner:
            return makeGraphicCornerTemplate()
        case .graphicBezel:
            return makeGraphicBezelTemplate()
        case .graphicCircular:
            return makeGraphicCircularTemplate()
        case .graphicRectangular:
            return makeGraphicRectangularTemplate()
        case .graphicExtraLarge:
            return makeGraphicExtraLargeTemplate()
        @unknown default:
            return nil
        }
    }
    
    // MARK: - Legacy Templates
    
    private func makeCircularSmallTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateCircularSmallSimpleImage()
        template.imageProvider = CLKImageProvider(onePieceImage: UIImage(systemName: "mic.circle.fill")!)
        template.imageProvider.tintColor = .red
        return template
    }
    
    private func makeModularSmallTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateModularSmallSimpleImage()
        template.imageProvider = CLKImageProvider(onePieceImage: UIImage(systemName: "mic.fill")!)
        template.imageProvider.tintColor = .red
        return template
    }
    
    private func makeModularLargeTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateModularLargeStandardBody()
        template.headerTextProvider = CLKTextProvider(format: "VoiceInk")
        template.body1TextProvider = CLKTextProvider(format: "Tap to record")
        template.body2TextProvider = CLKTextProvider(format: "")
        return template
    }
    
    private func makeUtilitarianSmallTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateUtilitarianSmallSquare()
        template.imageProvider = CLKImageProvider(onePieceImage: UIImage(systemName: "mic.fill")!)
        template.imageProvider.tintColor = .red
        return template
    }
    
    private func makeUtilitarianLargeTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateUtilitarianLargeFlat()
        template.textProvider = CLKTextProvider(format: "VoiceInk")
        template.imageProvider = CLKImageProvider(onePieceImage: UIImage(systemName: "mic.fill")!)
        template.imageProvider.tintColor = .red
        return template
    }
    
    private func makeExtraLargeTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateExtraLargeSimpleImage()
        template.imageProvider = CLKImageProvider(onePieceImage: UIImage(systemName: "mic.circle.fill")!)
        template.imageProvider.tintColor = .red
        return template
    }
    
    // MARK: - Modern Graphic Templates
    
    private func makeGraphicCornerTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateGraphicCornerTextImage()
        template.textProvider = CLKTextProvider(format: "Record")
        template.imageProvider = CLKFullColorImageProvider(fullColorImage: UIImage(systemName: "mic.circle.fill")!)
        return template
    }
    
    private func makeGraphicBezelTemplate() -> CLKComplicationTemplate {
        let circularTemplate = CLKComplicationTemplateGraphicCircularImage()
        circularTemplate.imageProvider = CLKFullColorImageProvider(fullColorImage: UIImage(systemName: "mic.circle.fill")!)
        
        let template = CLKComplicationTemplateGraphicBezelCircularText()
        template.circularTemplate = circularTemplate
        template.textProvider = CLKTextProvider(format: "VoiceInk • Tap to record")
        
        return template
    }
    
    private func makeGraphicCircularTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateGraphicCircularImage()
        template.imageProvider = CLKFullColorImageProvider(fullColorImage: UIImage(systemName: "mic.circle.fill")!)
        return template
    }
    
    private func makeGraphicRectangularTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateGraphicRectangularStandardBody()
        template.headerTextProvider = CLKTextProvider(format: "VoiceInk")
        template.body1TextProvider = CLKTextProvider(format: "Tap to record")
        template.body2TextProvider = CLKTextProvider(format: "Quick transcription")
        return template
    }
    
    private func makeGraphicExtraLargeTemplate() -> CLKComplicationTemplate {
        let template = CLKComplicationTemplateGraphicExtraLargeCircularImage()
        template.imageProvider = CLKFullColorImageProvider(fullColorImage: UIImage(systemName: "mic.circle.fill")!)
        return template
    }
}

// MARK: - Complication Update

extension ComplicationController {
    static func reloadComplications() {
        let server = CLKComplicationServer.sharedInstance()
        for complication in server.activeComplications ?? [] {
            server.reloadTimeline(for: complication)
        }
    }
}