"""
Asynchronous Analysis Tasks
"""

import logging
import time
from celery import current_task
from typing import Dict, Any, Optional
from app.tasks.celery_app import create_celery_app
from app.services.analysis_service import AnalysisService
from app.models.analysis import Analysis
import datetime

logger = logging.getLogger(__name__)

# Create Celery instance
celery = create_celery_app()


@celery.task(bind=True, name='app.tasks.analysis_tasks.process_analysis_async')
def process_analysis_async(self, analysis_id: str) -> Dict[str, Any]:
    """
    Asynchronously process cricket analysis
    
    Args:
        analysis_id: ID of the analysis to process
        
    Returns:
        Dict with processing results
    """
    try:
        logger.info(f"Starting async analysis processing for {analysis_id}")
        
        # Update task progress
        self.update_state(
            state='PROGRESS',
            meta={'current': 0, 'total': 5, 'status': 'Initializing analysis...'}
        )
        
        # Initialize analysis service
        analysis_service = AnalysisService()
        
        # Get analysis record
        analysis = Analysis.objects(id=analysis_id).first()
        if not analysis:
            raise Exception("Analysis not found")
        
        # Update progress: Step 1 - Pose Detection
        self.update_state(
            state='PROGRESS',
            meta={'current': 1, 'total': 5, 'status': 'Detecting pose landmarks...'}
        )
        
        # Process the analysis
        success, message, result = analysis_service.process_analysis(analysis_id)
        
        if not success:
            # Update task state to failure
            self.update_state(
                state='FAILURE',
                meta={'error': message}
            )
            raise Exception(f"Analysis processing failed: {message}")
        
        # Update progress: Complete
        self.update_state(
            state='SUCCESS',
            meta={
                'current': 5, 
                'total': 5, 
                'status': 'Analysis completed successfully',
                'result': result
            }
        )
        
        logger.info(f"Async analysis processing completed for {analysis_id}")
        
        return {
            'success': True,
            'analysis_id': analysis_id,
            'message': message,
            'result': result
        }
        
    except Exception as e:
        logger.error(f"Error in async analysis processing for {analysis_id}: {e}")
        
        # Update analysis record with error
        try:
            analysis = Analysis.objects(id=analysis_id).first()
            if analysis:
                analysis.update_status('failed', error=str(e))
        except:
            pass
        
        # Update task state
        self.update_state(
            state='FAILURE',
            meta={'error': str(e)}
        )
        
        raise Exception(str(e))


@celery.task(name='app.tasks.analysis_tasks.cleanup_old_analyses')
def cleanup_old_analyses() -> Dict[str, Any]:
    """
    Clean up old failed analyses and orphaned files
    
    Returns:
        Dict with cleanup results
    """
    try:
        logger.info("Starting cleanup of old analyses")
        
        # Define cleanup criteria
        cutoff_date = datetime.datetime.utcnow() - datetime.timedelta(days=30)
        
        # Find old failed analyses
        old_failed_analyses = Analysis.objects(
            status='failed',
            created_at__lt=cutoff_date
        )
        
        deleted_count = 0
        for analysis in old_failed_analyses:
            try:
                # Delete associated files
                if analysis.file_path:
                    from app.services.storage_service import StorageService
                    storage_service = StorageService()
                    storage_service.delete_file(analysis.file_path)
                
                # Delete analysis record
                analysis.delete()
                deleted_count += 1
                
            except Exception as e:
                logger.error(f"Error deleting analysis {analysis.id}: {e}")
                continue
        
        logger.info(f"Cleanup completed: {deleted_count} old analyses deleted")
        
        return {
            'success': True,
            'deleted_count': deleted_count,
            'cutoff_date': cutoff_date.isoformat()
        }
        
    except Exception as e:
        logger.error(f"Error in cleanup task: {e}")
        return {
            'success': False,
            'error': str(e)
        }


@celery.task(name='app.tasks.analysis_tasks.generate_reports')
def generate_reports() -> Dict[str, Any]:
    """
    Generate periodic analytics reports
    
    Returns:
        Dict with report generation results
    """
    try:
        logger.info("Starting report generation")
        
        from app.services.analytics_service import AnalyticsService
        analytics_service = AnalyticsService()
        
        # Generate weekly report
        report_data = analytics_service.generate_weekly_report()
        
        # Store report (could be sent via email, saved to file, etc.)
        # For now, just log the key metrics
        logger.info(f"Weekly report generated - Total analyses: {report_data.get('total_analyses', 0)}")
        
        return {
            'success': True,
            'report_type': 'weekly',
            'generated_at': datetime.datetime.utcnow().isoformat(),
            'data': report_data
        }
        
    except Exception as e:
        logger.error(f"Error in report generation task: {e}")
        return {
            'success': False,
            'error': str(e)
        }


@celery.task(name='app.tasks.analysis_tasks.process_batch_analysis')
def process_batch_analysis(analysis_ids: list) -> Dict[str, Any]:
    """
    Process multiple analyses in batch
    
    Args:
        analysis_ids: List of analysis IDs to process
        
    Returns:
        Dict with batch processing results
    """
    try:
        logger.info(f"Starting batch processing for {len(analysis_ids)} analyses")
        
        results = []
        analysis_service = AnalysisService()
        
        for i, analysis_id in enumerate(analysis_ids):
            try:
                success, message, result = analysis_service.process_analysis(analysis_id)
                results.append({
                    'analysis_id': analysis_id,
                    'success': success,
                    'message': message
                })
                
                # Update progress
                if current_task:
                    current_task.update_state(
                        state='PROGRESS',
                        meta={
                            'current': i + 1, 
                            'total': len(analysis_ids),
                            'status': f'Processing analysis {i + 1} of {len(analysis_ids)}'
                        }
                    )
                
            except Exception as e:
                logger.error(f"Error processing analysis {analysis_id}: {e}")
                results.append({
                    'analysis_id': analysis_id,
                    'success': False,
                    'message': str(e)
                })
        
        successful_count = sum(1 for r in results if r['success'])
        
        logger.info(f"Batch processing completed: {successful_count}/{len(analysis_ids)} successful")
        
        return {
            'success': True,
            'total_processed': len(analysis_ids),
            'successful_count': successful_count,
            'failed_count': len(analysis_ids) - successful_count,
            'results': results
        }
        
    except Exception as e:
        logger.error(f"Error in batch processing: {e}")
        return {
            'success': False,
            'error': str(e)
        }